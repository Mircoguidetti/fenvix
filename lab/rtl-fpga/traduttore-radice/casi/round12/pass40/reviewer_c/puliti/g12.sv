// logarithmic multiplier table by constant function and indexed part select with signed offsets, circular convolution lines
module g12 (input logic clk, input logic signed [7:0] x, input logic v, input logic [2:0] tap, output logic signed [19:0] y); localparam int T=8; logic signed [7:0] z [-3:4]; localparam logic signed [7:0] H [-3:4] = '{-8'sd3, 8'sd7, -8'sd21, 8'sd64, 8'sd64, -8'sd21, 8'sd7, -8'sd3};
 always_ff @(posedge clk) if (v) begin z[-3] <= x; for (int i=-2;i<=4;i++) z[i] <= z[i-1]; end
 always_ff @(posedge clk) begin automatic logic signed [19:0] s='0; for (int i=-3;i<=4;i++) s += z[i]*H[i]; y <= s + z[signed'({1'b0,tap})-3]; end endmodule
