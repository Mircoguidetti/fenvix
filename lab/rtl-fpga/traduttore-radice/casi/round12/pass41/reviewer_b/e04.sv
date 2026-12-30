// $signed idx, neg ranges, ascending, 2 dims with +:, [-4:3]
module e04(input logic clk, input logic signed [2:0] i, input logic [2:0] u, input logic [7:0] d, output logic [7:0] a, output logic [3:0] b, output logic c, output logic [7:0] e);
 logic [7:0] m [-4:3]; logic [-4:3] v; logic [3:0][-1:6] w; logic [7:-8] z;
 always_ff @(posedge clk) begin m[i] <= d; v[i] <= d[0]; w[u[1:0]][i +: 2] <= d[1:0]; z[i -: 3] <= d[2:0]; end
 assign a = m[i]; assign c = v[i]; assign b = {w[u[1:0]][u[2:1]], z[i]}; assign e = z[i +: 4] ; endmodule
