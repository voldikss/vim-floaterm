" tests for :FloatermToggle

function! Test_01_toggle() abort
  Log '# FloatermToggle'
    FloatermToggle
    Assert IsInFloatermBuffer()
    FloatermToggle
    AssertEqual '', &filetype

  Log '# FloatermToggle!'
    FloatermKill!
    Assert empty(floaterm#buflist#gather())
    " FloatermToggle! should open floaterm if there are no floaterms opened yet.
    FloatermToggle!
    Assert IsInFloatermBuffer()
    " NOTE: the 2 floaterms must have different positions can `:FloatermShow!
    " ` take effect
    FloatermNew --position=left
    let bufnr1 = bufnr('%')
    FloatermNew --position=right
    let bufnr2 = bufnr('%')

    if has('nvim')
      Log '  * FloatermToggle! to hide'
      FloatermToggle!
      Assert !BufWinExists(bufnr1)
      Assert !BufWinExists(bufnr2)

      Log '  * FloatermToggle! to show'
      FloatermToggle!
      Assert BufWinExists(bufnr1)
      Assert BufWinExists(bufnr2)
    endif

  Log '# [N]FloatermToggle'
    FloatermNew
    let bufnr1 = bufnr('%')
    FloatermToggle
    FloatermNew
    let bufnr2 = bufnr('%')
    FloatermToggle
    execute bufnr1 . 'FloatermToggle'
    AssertEqual bufnr1, bufnr('%')
    execute bufnr2 . 'FloatermToggle'
    AssertEqual bufnr2, bufnr('%')

  Log '# FloatermToggle name, named floaterm exists'
    FloatermNew --name=ft1
    FloatermToggle
    FloatermNew --name=ft2
    FloatermToggle

    FloatermToggle ft1
    AssertEqual 'ft1', b:floaterm_name
    FloatermToggle ft2
    AssertEqual 'ft2', b:floaterm_name
    FloatermToggle ft3
    AssertEqual 'ft3', b:floaterm_name

  FloatermKill!
  stopinsert
endfunction

function! Test_02_toggle_split_restores_origin() abort
  tabnew
  let first_winid = win_getid()
  vnew
  let second_winid = win_getid()
  try
    for wintype in ['split', 'vsplit']
      call win_gotoid(second_winid)
      execute 'FloatermNew --name=focus-test --wintype=' . wintype . ' --position=bottom'
      FloatermToggle focus-test
      AssertEqual second_winid, win_getid()

      call win_gotoid(first_winid)
      FloatermToggle focus-test
      FloatermToggle focus-test
      AssertEqual first_winid, win_getid()

      call win_gotoid(second_winid)
      FloatermToggle focus-test
      call win_gotoid(first_winid)
      FloatermHide focus-test
      AssertEqual first_winid, win_getid()
      FloatermKill focus-test
    endfor
  finally
    FloatermKill!
    stopinsert
    tabclose!
  endtry
endfunction

call RunTests()
