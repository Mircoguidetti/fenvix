//C clk=2
module c130(input clk, input [16:0] a0, input signed [95:0] a1, input signed [15:0] a2, input signed [8:0] a3, input signed [32:0] a4, input signed [63:0] a5, output logic [30:0] o0, output logic signed [95:0] o1, output logic [0:0] o2, output logic [63:0] o3, output logic [95:0] o4, output logic [99:0] o5, output logic signed [8:0] o6);
wire [16:0] w0 = a0 ^ a4;
wire [14:0] w1 = a2 >> a1;
wire signed [64:0] w2 = a5 * a3;
always_ff @(posedge clk) o0 <= (|a4 ? ({a4, a5} ^ (1'b1 - 64'h8000000000000000)) : (^a3 ? 32'(0) : (a5 ** a3)));
assign o1 = $signed($signed($unsigned(w2)));
always_comb if ({3{w1}}) o2 = ((a5 | a5) * ~(a1)); else o2 = (2 ** w2);
wire [32:0] t6; assign t6 = {<<8{a4}};
assign o3 = (((a1 << a3) & (40'd7 ** a3)) & {3{a3}});
wire [15:0] t8; assign t8 = {<<8{a2}};
wire [63:0] t9; assign t9 = {<<56{a5}};
always_comb case ((a5 ^ a5)) 0: o4 = ((2 ** a3) + t9); w2: o4 = (&w2 ? w0 : a0); default: o4 = ((a5 >> 52) ^ {4{a1}}); endcase
wire [95:0] t11; assign t11 = {<<32{a1}};
assign o5 = w0[7:1];
wire [64:0] t13; assign t13 = {<<8{w2}};
wire [8:0] t14; assign t14 = {<<4{a3}};
always_ff @(posedge clk) o6 <= (t13 | ({3{a1}} != (a1 * w0)));
endmodule
