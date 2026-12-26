//C clk=2
module c116(input clk, input signed [62:0] a0, input [14:0] a1, input [31:0] a2, input signed [15:0] a3, input signed [127:0] a4, input [69:0] a5, output logic signed [31:0] o0, output logic [127:0] o1, output logic signed [30:0] o2, output logic signed [8:0] o3, output logic signed [4:0] o4, output logic [32:0] o5, output logic signed [15:0] o6);
wire signed [16:0] w0 = a0 - a2;
wire signed [64:0] w1 = a0 - a4;
wire [4:0] w2 = a4 >> a0;
wire [14:0] t3; assign t3 = {<<2{a1}};
wire [69:0] t4; assign t4 = {<<4{a5}};
wire [4:0] t5; assign t5 = {<<{w2}};
always_comb if (~((a3 < a3))) o0 = {a1, a1}; else o0 = ((a5 || a1) | (a4 ** $unsigned(w2)));
wire [31:0] t7; assign t7 = {<<40{a2}};
wire [127:0] t8; assign t8 = {<<16{a4}};
assign o1 = (((a3 << a3) || t7) - ((a5 || a4) <<< (2 | 32'hffffffff)));
wire [127:0] t10; assign t10 = {<<{a4}};
always_comb case ((w0 * a0)) 33'h1ffffffff: o2 = ((!a3 ? a3 : 2) <<< 46); a3: o2 = (1'b1 < a2); default: o2 = ((a0 << w2) & (a2 ** 2)); endcase
wire [64:0] t12; assign t12 = {<<16{w1}};
always_comb case ((a0 - a0)) 1: o3 = ((a4 - 1'b1) * (a0 * w1)); a4: o3 = (w1 >>> w1); default: o3 = (&a1 ? (|a0 ? 3 : 64'd2) : (2 << w2)); endcase
assign o4 = (($signed(a1) ** w2) || ((w0 * a3) * (a1 << w2)));
always_ff @(posedge clk) o5 <= (($unsigned(a5) * (a1 != a4)) << w2);
wire [64:0] t16; assign t16 = {<<32{w1}};
always_ff @(posedge clk) o6 <= (63'((w1 <<< 19)) >= ((a0 >>> w2) ^ (8'sd5 | 64'h8000000000000000)));
endmodule
