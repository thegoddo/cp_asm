section .data
  msg_arg_err db "Usage: src_file dest_file", 10, 0
  msg_arg_err_len equ $ - msg_arg_err

  msg_open_src_err db "we cannot open the src file:(", 10, 0
  msg_open_src_err_len equ $ - msg_open_src_err

  msg_open_dest_err db "we cannot open the dest file :(", 10, 0
  msg_open_dest_err_len equ $ - msg_open_dest_err

  msg_read_err db "We cannot read from source file", 10, 0
  msg_read_err_len equ  $ - msg_read_err




section .bss
  src_fd resq 1
  dest_fd resq 1
  buffer resb 1094


section .text
global _start

_start:
  cmp [rsp], 2
  jl .arg_err

  ; opening the source file
  mov rax, 2 ;open syscall number
  mov rdi, [rsp + 16 ] ;get the source file
  mov rsi, 0 ;read only
  mov rdx, 0 ; permission to create a new file, we are not creating one so 0
  syscall

  cmp rax, 0
  jl .src_open_err

  ; saving the source filedescriptor in src_fd
  mov [src_fd], rax

  ; now opening the dest file
  mov rax, 2 ; open syscall number
  mov rdi, [rsp + 24]
  mov rsi, 0x241 ; O_RDONLY | O_WRONLY | O_CRONLY
  mov rdx, 0x1A4 ; READ and WRITE
  syscall

  cmp rax, 0
  jl .dest_open_err

  ; saving the dest file descriptor in [dest_fd]
  mov [dest_fd], rax



; this part will be copying from the source file and writing in the dest file
.copy_loop:
  mov rax, 0 ; read syscall number
  mov rdi, [src_fd]
  mov rsi, buffer
  mov rdx, 1094
  syscall

  cmp rax, 0
  je .done

  jl .read_err

  mov rdx, rax

  ; write the data from the buffer into the dest file
  mov rax, 1; write syscall number
  mov rdi, [dest_fd]
  mov rsi, buffer
  ; rdx already contain how many bytes to write
  syscall

  jmp .copy_loop

.done:
  ; close the src_fd 
  mov rax, 3; close syscall number
  mov rdi, [src_fd]
  syscall

  ; close the dest_fd
  mov rax, 3
  mov rdi, [dest_fd]
  syscall

  jmp program_end

.arg_err:
  mov rax, 1
  mov rdi, 1
  mov rsi, msg_arg_err
  mov rdx, msg_arg_err_len
  syscall
  jmp program_end


.src_open_err:
  mov rax, 1
  mov rdi, 1
  mov rsi, msg_open_src_err
  mov rdx, msg_open_src_err_len
  syscall
  jmp program_end

.dest_open_err:
  mov rax, 1
  mov rdi, 1
  mov rsi, msg_open_dest_err
  mov rdx, msg_open_dest_err_len
  jmp program_end

.read_err:
  mov rax, 1
  mov rdi, 1
  mov rsi, msg_read_err
  mov rdx, msg_read_err_len
  jmp program_end

program_end:
  mov rax, 60 ; exit syscall number
  mov rdi, 0  ; 
  syscall

  
