module sub #(parameter int W = 8)(input clk, input [W-1:0] a, output logic [W-1:0] y);
  function automatic int f(input int n); f = 0; for (int i = 0; i < W; i++) if (T[i]) f = f + i; endfunction
  localparam logic [W-1:0] T = {W{1'b1}} ^ 5;
  localparam int M = f(W); assign y = a + M;
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, output logic [7:0] z);
  sub #(.W(16)) u(clk, a, y); sub v(clk, a[7:0], z); 
endmodule
