module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_2050000047(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 wire [32:0] k0; assign k0 = {24'h800000, 9'hff};
 wire signed [30:0] k1; assign k1 = {19'h40000, 12'hfff};
 wire [31:0] k2; assign k2 = 32'h4603406;
 wire [30:0] w0 = (k0 & (b / k1));
 logic [2:0] w1; always_comb w1 = ($signed(4'h8) >= k0[29:0]);
 always_ff @(posedge clk) if ((c / w1)) o0 <= ((w0 ? k1 : b) == (a / k0)); else o0 <= (4'hf | 8'h1);
 always_ff @(posedge clk) if ((k1 < 32'h0)) o1 <= ((k0 - w0) ^ (k0 >= c)); else o1 <= -(c);
 always_ff @(posedge clk) o2 <= ((k2 | k0) | (4'hf / k2));
endmodule
