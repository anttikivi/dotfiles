" TODO: My most recent projects use different widths, check the proper values
" later.
setlocal colorcolumn=72,79

let b:undo_ftplugin = get(b:, 'undo_ftplugin', '')
let b:undo_ftplugin ..= (empty(b:undo_ftplugin) ? '' : ' | ')
            \ .. 'setlocal colorcolumn<'
