module sub #(parameter int W = 8, parameter logic [W-1:0] INIT = '0)(input clk, input [W-1:0] a, output logic [W-1:0] y);
  function automatic int msb(input logic [W-1:0] v); msb = -1; for (int i = 0; i < W; i++) if (v[i]) msb = i; endfunction
  localparam int M = msb(INIT); assign y = a + M;
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, output logic [7:0] z);
  sub #(.W(16), .INIT(16'h0a50)) u(clk, a, y); sub v(clk, a[7:0], z); 
endmodule
