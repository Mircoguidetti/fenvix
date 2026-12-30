module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module case_840601053(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 logic signed [63:0] k0; always_comb begin k0 = 64'hc0384cbe9901f188; k0 = k0 ^ 64'ha856c2449537a41d; end
 wire signed [30:0] k1; assign k1 = 31'h3fffffff;
 struct packed {logic [2:0] g; logic signed [7:0] f; logic h;} sk2; assign sk2 = {3'd0, 8'h95, 1'b1}; wire signed [7:0] k2 = sk2.f;
 logic signed [69:0] mk3 [2]; assign mk3[0] = 70'h0; assign mk3[1] = 70'h3fffffffffffffffff; wire signed [69:0] k3 = mk3[0];
 logic [63:0] w0; always_comb w0 = ((k2 + 8'hff) & ~(c));
 logic signed [7:0] w1; always_comb w1 = ((32'h8511bc20 / 32'h0) ^ {b, k1});
 always_ff @(posedge clk) o0 <= (-(8'h0) ? (k3 & 8'h7f) : $signed(8'h80));
 always_ff @(posedge clk) o1 <= ((w1 / a) * |(w0));
 always_ff @(posedge clk) if ((a % b)) o2 <= 32'((32'h1 + c)); else o2 <= (w0 >= a);
endmodule
