module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module t(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 struct packed {logic [2:0] g; logic signed [7:0] f; logic h;} sk0; assign sk0 = {3'd4, 8'h70, 1'b1}; wire signed [7:0] k0 = sk0.f;
 wire signed [63:0] k1; pass #(64) uk1(.i(64'h8000000000000000), .o(k1));
 wire signed [7:0] k2; assign k2 = 8'h7f;
 logic signed [69:0] k3; always_comb begin k3 = 70'h1; k3 = k3 ^ 70'h3fffffffffffffffff; end
 logic [63:0] w0; always_comb w0 = ($signed(k3) % c[33]);
 wire signed [0:0] w1 = ($signed(8'hff) ^ b[4:0]);
 always_ff @(posedge clk) if ((k1 ? k3 : k0)) o0 <= ((k1 % 4'hf) ^ (w1 % k3)); else o0 <= {k2, k3};
 assign o1 = $signed((w1 >> k3));
 always_ff @(posedge clk) o2 <= ((32'h658347af >> w0) / {c, k3});
endmodule
