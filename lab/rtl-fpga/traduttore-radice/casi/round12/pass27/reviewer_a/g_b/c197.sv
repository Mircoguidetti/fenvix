//C clk=2
module c197(input clk, input signed [99:0] a0, input [64:0] a1, input [95:0] a2, input [95:0] a3, input [2:0] a4, input signed [63:0] a5, output logic [39:0] o0, output logic [15:0] o1, output logic signed [127:0] o2, output logic [1:0] o3, output logic [4:0] o4, output logic [31:0] o5, output logic signed [47:0] o6);
wire [30:0] w0 = a3 * a5;
wire signed [4:0] w1 = a3 >> a2;
wire [15:0] w2 = w1 >> a1;
wire [95:0] t3; assign t3 = {<<16{a3}};
assign o0 = (((a3 | a1) >>> $unsigned(-8'sd3)) & ((&a2 ? a0 : w2) <<< 29));
wire [95:0] t5; assign t5 = {<<2{a2}};
always_comb if (((3 ** $unsigned(a5)) + (w1 & w1))) o1 = ((a5 ^ 40'd7) >> w1); else o1 = ((a1 < w1) || (w1 <<< 48));
wire [63:0] t7; assign t7 = {<<8{a5}};
always_comb case ((a3 | a0)) 64'h8000000000000000: o2 = $unsigned((a0 | a3)); w2: o2 = (1'b1 >>> a4); default: o2 = ((!a1 ? a2 : 1) << (a2 & a4)); endcase
wire [99:0] t9; assign t9 = {<<48{a0}};
always_ff @(posedge clk) o3 <= (&w0 ? ({w2, a3} | (w1 <= a1)) : ({a2, w2} + (a5 >>> w0)));
wire [99:0] t11; assign t11 = {<<2{a0}};
wire [30:0] t12; assign t12 = {<<{w0}};
assign o4 = (^a0 ? $countones(w0) : ((w0 & a1) + $unsigned(w2)));
wire [99:0] t14; assign t14 = {<<16{a0}};
wire [64:0] t15; assign t15 = {<<32{a1}};
always_comb if (((w0 * 0) > (-1 ** a4))) o5 = 32'(t15); else o5 = 100'(31'(a3));
always_comb if ({1{w1}}) o6 = ((a5 && 3) | (a0 >> a0)); else o6 = 48'((!w1 ? a2 : 32'hffffffff));
endmodule
