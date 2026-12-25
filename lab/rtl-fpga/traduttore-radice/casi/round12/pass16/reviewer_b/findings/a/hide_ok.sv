module hide(input clk, input [7:0] a, input [2:0] i, input [3:0] d, output reg [7:0] x, output [3:0] y);
  function automatic [7:0] rev(input [7:0] v);
    for (int k = 0; k < 8; k = k + 1) rev[k] = v[7-k]; endfunction
  function automatic [7:0] gray(input [7:0] v);
    for (int k = 0; k < 8; k = k + 1) gray[k] = ^(v >> k); endfunction
  function automatic [7:0] odd(input [7:0] v);
    for (int k = 0; k < 8; k = k + 1) odd[k] = v[k] ^ k[0]; endfunction
  reg [3:0] m [0:3];
  always @(posedge clk) x <= rev(a) + gray(a) + odd(a);
  always @(posedge clk) m[i[1:0]] <= d;
  assign y = m[0];
endmodule
