//C clk=2
module c275(input clk, input [95:0] a0, input [47:0] a1, input [16:0] a2, input [127:0] a3, input signed [1:0] a4, input [95:0] a5, output logic [30:0] o0, output logic signed [2:0] o1, output logic [39:0] o2, output logic signed [69:0] o3, output logic signed [99:0] o4, output logic [32:0] o5, output logic [15:0] o6);
wire [4:0] w0 = a4 >> a0;
wire [31:0] w1 = a2 >> a4;
wire [1:0] w2 = a4 ^ w1;
wire [16:0] t3; assign t3 = {<<40{a2}};
wire [95:0] t4; assign t4 = {<<4{a5}};
assign o0 = (t3 - ~((a5 >> 5)));
assign o1 = (65'((a3 << a5)) * ((a3 - w0) && {a5, w2}));
wire [95:0] t7; assign t7 = {<<16{a5}};
always_ff @(posedge clk) o2 <= (100'(3'(w2)) & t7);
wire [95:0] t9; assign t9 = {<<2{a5}};
always_comb case ((2 ** $unsigned(a0))) 3: o3 = w0[0:0]; a2: o3 = 17'(a5); default: o3 = ((|a5 ? a2 : a2) - {w1, a3}); endcase
always_comb if ({a5, a5}) o4 = ((a2 + a5) << a4); else o4 = $countones(a5);
wire [16:0] t12; assign t12 = {<<8{a2}};
always_comb if ((96'(1) ? (a5 - 33'h1ffffffff) : (2 ** 2))) o5 = ((a0 ^ w2) | (w0 ^ a1)); else o5 = (~(a3) << (33'h1ffffffff ^ a5));
wire [127:0] t14; assign t14 = {<<4{a3}};
always_ff @(posedge clk) o6 <= ({a2, a2} <<< {a2, a2});
endmodule
