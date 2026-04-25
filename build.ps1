Write-Host "Building Error Visualizar Compiler..."
try {
    $bison_cmd = if (Get-Command bison -ErrorAction SilentlyContinue) { "bison" } else { "win_bison" }
    $flex_cmd = if (Get-Command flex -ErrorAction SilentlyContinue) { "flex" } else { "win_flex" }
    
    Invoke-Expression "$bison_cmd -d parser.y"
    Invoke-Expression "$flex_cmd lexer.l"
    gcc main.c lex.yy.c parser.tab.c symbol_table.c error_handler.c -o compiler.exe
    if ($LASTEXITCODE -eq 0) {
        Write-Host -ForegroundColor Green "Build successful."
    } else {
        Write-Host -ForegroundColor Red "Build failed."
    }
} catch {
    Write-Host -ForegroundColor Red "Missing dependencies (win_bison, win_flex, or gcc required in PATH)."
}
