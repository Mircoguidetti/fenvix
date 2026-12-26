module sub #(parameter int W = 8, parameter logic [W-1:0] INIT = '0, parameter logic [3:0][7:0] TB = {8'd1, 8'd2, 8'd3, 8'd4}, parameter int IDX = 0)(input clk, input [W-1:0] a, output logic [W-1:0] y);
  localparam logic [W:0] G = {1'b1, INIT}; function automatic int msb(input logic [W-1:0] v); msb = -1; for (int i = 0; i < W; i++) if (v[i]) msb = i; endfunction
  localparam int M = msb(INIT); localparam logic [7:0] K = TB[IDX]; 
  if (M >= 0 && INIT[M]) begin : g always_ff @(posedge clk) y <= a ^ {G[W-1:1], G[W]} ^ K; end else begin : h always_ff @(posedge clk) y <= a + K; end
endmodule
module t(input clk, input [15:0] a, output logic [15:0] y, output logic [7:0] z, output logic [4:0] x);
  sub #(.W(16), .INIT(16'h0a50), .IDX(3)) u(clk, a, y); sub #(.IDX(1)) v(clk, a[7:0], z); sub #(5, 5'd1, {4{8'h11}}, 2) w(clk, a[4:0], x);
endmodule
