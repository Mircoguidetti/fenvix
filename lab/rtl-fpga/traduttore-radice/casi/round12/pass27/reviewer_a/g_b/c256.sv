//C clk=2
module c256(input clk, input [14:0] a0, input [31:0] a1, input [30:0] a2, input [2:0] a3, input [64:0] a4, input [6:0] a5, output logic signed [63:0] o0, output logic [1:0] o1, output logic [30:0] o2, output logic [69:0] o3, output logic signed [99:0] o4, output logic [127:0] o5, output logic [0:0] o6);
wire signed [64:0] w0 = a3 * a4;
wire signed [4:0] w1 = w0 >> a5;
wire [63:0] w2 = a1 * a0;
wire [31:0] t3; assign t3 = {<<32{a1}};
wire [63:0] t4; assign t4 = {<<40{w2}};
wire [31:0] t5; assign t5 = {<<40{a1}};
always_ff @(posedge clk) o0 <= t5;
wire [2:0] t7; assign t7 = {<<4{a3}};
always_comb case ((a0 >>> a2)) 1: o1 = 48'({w1, a2}); a4: o1 = (a3 ** a5); default: o1 = ((a2 | a0) >>> 52); endcase
wire [4:0] t9; assign t9 = {<<25{w1}};
always_comb case (w0[32:19]) 2: o2 = 8'((2 ** 2)); w0: o2 = (64'h8000000000000000 + a4); default: o2 = ({w0, a3} + (w2 <<< 37)); endcase
wire [4:0] t11; assign t11 = {<<62{w1}};
always_ff @(posedge clk) o3 <= (((2 << 60) - $signed(a2)) != t11);
always_comb case ({a5, w0}) 64'd2: o4 = (^a4 ? (w0 ^ w0) : (a4 ^ 1)); a4: o4 = $countones(w0); default: o4 = ((w1 ** 2) & (33'h1ffffffff && a5)); endcase
wire [6:0] t14; assign t14 = {<<2{a5}};
always_comb case ((w1 ^ a2)) 64'h8000000000000000: o5 = ((40'd7 + 33'h1ffffffff) ? (&w1 ? a0 : a4) : (a0 <= -1)); a5: o5 = (33'h1ffffffff <<< a2); default: o5 = ((-1 ** w2) * (32'hffffffff | a5)); endcase
assign o6 = (((a4 * w2) ? (a4 != w2) : (|a3 ? w2 : 33'h1ffffffff)) + ((w1 != a5) & {a2, w0}));
endmodule
