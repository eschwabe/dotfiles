" ALE Settings

" check buffers when they change or are saved, not when they open
let g:ale_lint_on_enter = 0

" mark problems in the sign column only
let g:ale_set_highlights = 0
let g:ale_sign_error = '✗'
let g:ale_sign_warning = '⚠'

" c and c++ language settings
let g:ale_c_cc_options = '-std=gnu11 -Wall -Isrc -Isrc/include'
let g:ale_cpp_cc_options = '-std=gnu++17 -Wall -Isrc -Isrc/include'
