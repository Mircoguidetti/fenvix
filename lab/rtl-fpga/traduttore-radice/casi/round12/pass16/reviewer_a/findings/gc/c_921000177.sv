module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module t(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 logic signed [31:0] k0; always_comb begin k0 = 32'h3b055680; k0 = k0 ^ 32'hffffffff; end
 wire signed [63:0] k1; pass #(64) uk1(.i(64'h8000000000000000), .o(k1));
 logic signed [15:0] k2; always_comb begin k2 = 16'h52dc; k2 = k2 ^ 16'h7fff; end
 struct packed {logic [2:0] g; logic signed [7:0] f; logic h;} sk3; assign sk3 = {3'd0, 8'h0, 1'b1}; wire signed [7:0] k3 = sk3.f;
 wire [69:0] k4; assign k4 = 70'h1fffffffffffffffff;
 wire signed [2:0] k5; pass #(3) uk5(.i(3'h2), .o(k5));
 wire signed [0:0] w0 = (&(c) >> 40'(k0));
 logic signed [69:0] w1; always_comb w1 = ((b >> k5) ? (k0 / w0) : ^(k2));
 logic [31:0] w2; always_comb w2 = ((k1 % b) | k4);
 always_ff @(posedge clk) if ($signed(b)) o0 <= (-(k0) | (b >> c)); else o0 <= {32'h7fffffff, 8'h1};
 always_ff @(posedge clk) o1 <= (k3[4] >> (4'h8 << k5));
 always_ff @(posedge clk) o2 <= ((k4 % w0) + w1[35:0]);
endmodule
