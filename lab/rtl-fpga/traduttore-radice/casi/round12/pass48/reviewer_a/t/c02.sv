// 32 stage pipelined divider, square root and cordic, loops inside of a process
module t #(W=32)(input logic clk, input logic [W-1:0] n, d, output logic [W-1:0] q, r, output logic [15:0] sq, output logic signed [17:0] cx, cy, input logic signed [15:0] ang);
  logic [W-1:0] ns [W+1], ds [W+1], qs [W+1]; logic [W:0] rs [W+1];
  always_comb begin ns[0] = n; ds[0] = d; qs[0] = 0; rs[0] = 0; end
  for (genvar i = 0; i < W; i++) begin logic [W:0] a; logic g; assign a = {rs[i][W-1:0], ns[i][W-1]}; assign g = a >= {1'b0, ds[i]}; always_ff @(posedge clk) begin ns[i+1] <= ns[i] << 1; ds[i+1] <= ds[i]; qs[i+1] <= {qs[i][W-2:0], g}; rs[i+1] <= g ? a - {1'b0, ds[i]} : a; end end
  assign q = qs[W], r = rs[W][W-1:0];
  function automatic logic [15:0] isqrt(input logic [31:0] x); logic [31:0] rem, t; logic [15:0] root; rem = 0; root = 0; for (int i = 15; i >= 0; i--) begin rem = {rem[29:0], x[2*i +: 2]}; t = {14'b0, root, 2'b01}; root = root << 1; if (rem >= t) begin rem = rem - t; root[0] = 1; end end return root; endfunction
  always_ff @(posedge clk) sq <= isqrt(n);
  localparam logic signed [15:0] AT [12] = '{8192, 4836, 2555, 1297, 651, 326, 163, 81, 41, 20, 10, 5};
  always_ff @(posedge clk) begin automatic logic signed [17:0] x = 18'sd19898, y = 0, nx; automatic logic signed [15:0] z = ang; for (int i = 0; i < 12; i++) begin if (z >= 0) begin nx = x - (y >>> i); y = y + (x >>> i); z = z - AT[i]; end else begin nx = x + (y >>> i); y = y - (x >>> i); z = z + AT[i]; end x = nx; end cx <= x; cy <= y; end
endmodule
