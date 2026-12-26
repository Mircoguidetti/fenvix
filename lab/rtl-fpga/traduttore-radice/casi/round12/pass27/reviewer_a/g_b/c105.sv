//C clk=2
module c105(input clk, input signed [64:0] a0, input [32:0] a1, input signed [31:0] a2, input [32:0] a3, input signed [64:0] a4, input [39:0] a5, output logic signed [32:0] o0, output logic signed [31:0] o1, output logic [95:0] o2, output logic [62:0] o3, output logic [95:0] o4, output logic signed [62:0] o5, output logic signed [14:0] o6);
wire [7:0] w0 = a0 + a1;
wire signed [7:0] w1 = a2 * a3;
wire [6:0] w2 = a1 >> a5;
wire [32:0] t3; assign t3 = {<<16{a1}};
always_ff @(posedge clk) o0 <= ^(t3);
wire [32:0] t5; assign t5 = {<<42{a1}};
always_ff @(posedge clk) o1 <= (65'((-8'sd3 <= a5)) && ((a2 + a1) | (a3 < 32'hffffffff)));
wire [6:0] t7; assign t7 = {<<32{w2}};
always_comb if (($countones(a5) * (a1 ^ a0))) o2 = (a4 ** a2); else o2 = ((8'sd5 <<< 60) + (a1 * a5));
wire [64:0] t9; assign t9 = {<<32{a4}};
always_comb if (({w2, w1} >> (1 ^ 33'h1ffffffff))) o3 = (&w2 ? 15'(a2) : (-1 ** w2)); else o3 = ({4{w2}} + (w1 >>> a4));
always_comb case ((a4 >= w0)) -1: o4 = {a2, a3}; w2: o4 = (a4 != a4); default: o4 = ({2{a2}} - (!a4 ? -8'sd3 : a3)); endcase
wire [7:0] t12; assign t12 = {<<2{w1}};
wire [6:0] t13; assign t13 = {<<{w2}};
always_ff @(posedge clk) o5 <= t13;
wire [32:0] t15; assign t15 = {<<40{a3}};
always_ff @(posedge clk) o6 <= (~(a1[18:0]) ^ ((^w2 ? w1 : a3) & t15));
endmodule
