module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module t(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 wire [63:0] k0; pass #(64) uk0(.i(64'hb3bed67b2da7922), .o(k0));
 logic [31:0] k1; always_comb begin k1 = 32'h0; k1 = k1 ^ 32'h6fbf4e40; end
 wire signed [0:0] k2; assign k2 = { 1'h0};
 logic [32:0] w0; always_comb w0 = ((4'h8 / 8'h1) - c[21]);
 assign o0 = (b[28] >> (k0 << 4'h8));
 always_ff @(posedge clk) if ((k0 / 8'h1)) o1 <= a[5]; else o1 <= (a % 8'h0);
 assign o2 = ((k1 >> b) == (k2 >> k0));
endmodule
