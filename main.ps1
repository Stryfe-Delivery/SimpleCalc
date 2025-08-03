Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Main form setup
$form = New-Object System.Windows.Forms.Form
$form.Text = "PowerShell Calculator"
$form.Size = New-Object System.Drawing.Size(300,400)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false

# Display textbox
$display = New-Object System.Windows.Forms.TextBox
$display.Location = New-Object System.Drawing.Point(10,10)
$display.Size = New-Object System.Drawing.Size(265,30)
$display.Font = New-Object System.Drawing.Font("Arial",14)
$display.TextAlign = "Right"
$display.ReadOnly = $true
$form.Controls.Add($display)

# Button setup
$buttons = @()
$buttonLayout = @(
    '7', '8', '9', '/', 'C',
    '4', '5', '6', '*', '⌫',
    '1', '2', '3', '-', '=',
    '0', '.', '+'
)

# Create and position buttons
for ($i = 0; $i -lt $buttonLayout.Length; $i++) {
    $button = New-Object System.Windows.Forms.Button
    $button.Text = $buttonLayout[$i]
    $button.Size = New-Object System.Drawing.Size(50,50)
    
    # Calculate position
    $column = $i % 5
    $row = [Math]::Floor($i / 5)
    $button.Location = New-Object System.Drawing.Point(10 + ($column * 55), 50 + ($row * 55))
    
    # Special handling for equals button (double height)
    if ($button.Text -eq '=') {
        $button.Size = New-Object System.Drawing.Size(50,105)
        $button.Location = New-Object System.Drawing.Point(10 + (4 * 55), 50 + (2 * 55))
    }
    
    # Special handling for 0 button (double width)
    if ($button.Text -eq '0') {
        $button.Size = New-Object System.Drawing.Size(105,50)
        $button.Location = New-Object System.Drawing.Point(10, 50 + (3 * 55))
    }
    
    # Special handling for decimal button position
    if ($button.Text -eq '.') {
        $button.Location = New-Object System.Drawing.Point(10 + (1 * 55) + 55, 50 + (3 * 55))
    }
    
    $button.Font = New-Object System.Drawing.Font("Arial",12)
    $button.Add_Click({ ButtonClick $this })
    $form.Controls.Add($button)
    $buttons += $button
}

# Button click handler
function ButtonClick ($sender) {
    $text = $sender.Text
    
    switch ($text) {
        'C' {
            $display.Text = ""
            $global:lastValue = $null
            $global:currentOperation = $null
        }
        '⌫' {
            if ($display.Text.Length -gt 0) {
                $display.Text = $display.Text.Substring(0, $display.Text.Length - 1)
            }
        }
        '=' {
            if ($global:currentOperation -and $global:lastValue -ne $null) {
                try {
                    $result = Invoke-Expression "$global:lastValue $global:currentOperation $($display.Text)"
                    $display.Text = $result
                    $global:lastValue = $result
                    $global:currentOperation = $null
                }
                catch {
                    $display.Text = "Error"
                }
            }
        }
        '+' { '-' { '*' { '/' {
            if ($display.Text -ne '') {
                $global:lastValue = $display.Text
                $global:currentOperation = $text
                $display.Text = ""
            }
        }}}}
        default {
            $display.Text += $text
        }
    }
}

# Show form
$form.ShowDialog() | Out-Null
