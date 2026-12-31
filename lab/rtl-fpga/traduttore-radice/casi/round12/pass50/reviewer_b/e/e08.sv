// leading ones anticipator, posit-like, recursive module, casts
module lz #(parameter N=16, W=$clog2(N)+1)(input logic [N-1:0] x, output logic [W-1:0] n); if (N == 1) assign n = ~x; else begin : r localparam H = N/2; logic [W-2:0] a, b; lz #(H) u(x[N-1:H], a); lz #(H) l(x[H-1:0], b); assign n = a == H ? H + b : {1'b0, a}; end endmodule
module e08(input logic clk, input logic [15:0] x, output logic [4:0] n, output logic sg, output logic signed [5:0] rg, output logic [15:0] m, output int k);
  logic [15:0] a, i; logic [4:0] z; assign a = x[15] ? -x : x, i = a[14] ? ~{a[14:0], 1'b0} : {a[14:0], 1'b1}; lz #(16) u(i, z);
  always_ff @(posedge clk) begin n <= z; sg <= x[15]; rg <= a[14] ? 6'(z) - 6'sd1 : -6'(z); m <= {a[14:0], 1'b0} << (z + 1); k <= $clog2(int'(x[7:0])) + $countones(x) - int'($signed(x[3:0])); end
endmodule
