module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_840601059(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 wire [7:0] k0; assign k0 = 8'h80;
 wire signed [2:0] k1; assign k1 = 3'h4;
 wire signed [31:0] k2; pass #(32) uk2(.i(32'h1), .o(k2));
 wire signed [63:0] w0 = ((b / a) < (a % 32'h1));
 always_ff @(posedge clk) o0 <= {(k0 & 4'hc), (b / k1)};
 always_ff @(posedge clk) if (b) o1 <= ((32'h1a9bbf93 / 4'h0) < {w0, c}); else o1 <= (k2 & k0);
 always_ff @(posedge clk) if (4'(w0)) o2 <= ((k1 / b) ? k0[4] : (32'hffffffff & a)); else o2 <= {c, k1};
endmodule
