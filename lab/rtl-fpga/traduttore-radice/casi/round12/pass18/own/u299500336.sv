module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_299500336(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 logic [2:0] k0; initial k0 = 3'h4;
 wire [2:0] k1; assign k1 = { 3'h3};
 wire [69:0] k2; assign k2 = 70'h0;
 wire [30:0] w0 = ((4'h0 % 32'h7fffffff) * (k1 ? c : 32'hffffffff));
 always_ff @(posedge clk) o0 <= ((k2 / k2) ? c : (w0 | w0));
 assign o1 = (c[a[5:0]] / (32'hc96bbe1d / 32'h7fffffff));
 always_ff @(posedge clk) o2 <= (&(b) * |(w0));
endmodule
