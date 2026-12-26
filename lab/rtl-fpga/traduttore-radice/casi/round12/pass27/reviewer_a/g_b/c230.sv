//C clk=2
module c230(input clk, input [4:0] a0, input signed [30:0] a1, input [15:0] a2, input signed [99:0] a3, input [16:0] a4, input signed [4:0] a5, output logic [39:0] o0, output logic signed [31:0] o1, output logic [1:0] o2, output logic signed [1:0] o3, output logic [99:0] o4, output logic [32:0] o5, output logic [30:0] o6);
wire signed [32:0] w0 = a5 ^ a5;
wire signed [15:0] w1 = w0 ^ a3;
wire signed [31:0] w2 = w1 + w0;
always_ff @(posedge clk) o0 <= $countones(a2);
wire [30:0] t4; assign t4 = {<<42{a1}};
wire [4:0] t5; assign t5 = {<<{a0}};
always_ff @(posedge clk) o1 <= ~(t4);
wire [30:0] t7; assign t7 = {<<32{a1}};
always_ff @(posedge clk) o2 <= ((2 ** 2) >>> 22);
always_comb case (|(a2)) 3: o3 = $signed((a2 ^ a1)); a2: o3 = (w1 <<< a0); default: o3 = (2 ** 2); endcase
wire [31:0] t10; assign t10 = {<<8{w2}};
wire [32:0] t11; assign t11 = {<<32{w0}};
always_comb if (t10) o4 = $unsigned((a1 - w0)); else o4 = ((w0 ^ a2) * {a1, a1});
always_comb case ((a1 ^ 33'h1ffffffff)) 1'b1: o5 = {a0, a3}; w0: o5 = (-1 >>> w1); default: o5 = {4{a0}}; endcase
always_ff @(posedge clk) o6 <= (((a5 > a0) | (w0 == a5)) >>> a0);
endmodule
