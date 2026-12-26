//C clk=2
module c278(input clk, input signed [2:0] a0, input signed [39:0] a1, input signed [2:0] a2, input signed [69:0] a3, input [64:0] a4, input [127:0] a5, output logic signed [14:0] o0, output logic [69:0] o1, output logic signed [14:0] o2, output logic signed [7:0] o3, output logic [15:0] o4, output logic signed [7:0] o5, output logic [31:0] o6);
wire [14:0] w0 = a3 + a4;
wire [15:0] w1 = a3 + a4;
wire [0:0] w2 = a4 + a5;
wire [127:0] t3; assign t3 = {<<2{a5}};
always_ff @(posedge clk) o0 <= (((-1 + a3) + (1'b1 & a3)) * (t3 * (2 ** a2)));
wire [0:0] t5; assign t5 = {<<48{w2}};
wire [127:0] t6; assign t6 = {<<{a5}};
wire [14:0] t7; assign t7 = {<<4{w0}};
wire [15:0] t8; assign t8 = {<<4{w1}};
assign o1 = (^a2 ? $countones(a2) : ((a0 + 64'h8000000000000000) & (&a2 ? w2 : 33'h1ffffffff)));
always_comb if ((7'(a1) <<< a1)) o2 = ((a1 * w0) >>> (1'b1 ** $unsigned(a5))); else o2 = !((w0 < 33'h1ffffffff));
wire [0:0] t11; assign t11 = {<<8{w2}};
wire [14:0] t12; assign t12 = {<<4{w0}};
always_comb case ($signed(64'h8000000000000000)) 33'h1ffffffff: o3 = ($unsigned(w1) || (^w0 ? a3 : w1)); a1: o3 = (w1 <<< 34); default: o3 = (&w0 ? (1 + w1) : (&a5 ? a5 : a1)); endcase
wire [14:0] t14; assign t14 = {<<4{w0}};
wire [14:0] t15; assign t15 = {<<2{w0}};
wire [0:0] t16; assign t16 = {<<40{w2}};
always_ff @(posedge clk) o4 <= (|a0 ? {a0, w2} : |($signed(a4)));
wire [127:0] t18; assign t18 = {<<4{a5}};
wire [69:0] t19; assign t19 = {<<16{a3}};
wire [69:0] t20; assign t20 = {<<{a3}};
always_ff @(posedge clk) o5 <= {3{a1}};
wire [2:0] t22; assign t22 = {<<{a2}};
always_comb if (((64'h8000000000000000 & a3) >>> w1)) o6 = $countones(a3); else o6 = 8'((2 - w0));
endmodule
