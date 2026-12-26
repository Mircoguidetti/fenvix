module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_336601425(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 wire signed [15:0] k0 = 16'h7fff;
 wire [7:0] k1; assign k1 = 8'h80;
 wire signed [7:0] k2; assign k2 = { 8'h0};
 wire signed [7:0] k3; assign k3 = {3'h4, 5'hf};
 wire signed [0:0] k4; pass #(1) uk4(.i(1'h0), .o(k4));
 wire signed [31:0] k5 = 32'hffffffff;
 wire [32:0] w0 = {(b / k1), a[4]};
 logic [30:0] w1; always_comb w1 = ((a | c) + (w0 / c));
 wire signed [15:0] w2 = {(b == k1), (4'hf ? c : 32'h29776625)};
 always_ff @(posedge clk) if (c[3:0]) o0 <= k3[5:0]; else o0 <= (k0 & c);
 always_ff @(posedge clk) if (|(k1)) o1 <= ($signed(k0) % a[5]); else o1 <= (b % 8'h80);
 always_ff @(posedge clk) o2 <= ((8'h1 % 8'h0) - k3[2:0]);
endmodule
