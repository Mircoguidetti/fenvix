//C clk=2
module c108(input clk, input [127:0] a0, input [30:0] a1, input signed [39:0] a2, input signed [99:0] a3, input signed [99:0] a4, input signed [8:0] a5, output logic [2:0] o0, output logic [64:0] o1, output logic signed [1:0] o2, output logic [127:0] o3, output logic [95:0] o4, output logic signed [2:0] o5, output logic [8:0] o6);
wire signed [39:0] w0 = a5 ^ a1;
wire signed [64:0] w1 = a3 + a2;
wire [31:0] w2 = a5 >> a1;
wire [64:0] t3; assign t3 = {<<32{w1}};
wire [31:0] t4; assign t4 = {<<9{w2}};
always_ff @(posedge clk) o0 <= 70'(((40'd7 * 64'd2) ^ (a4 ^ w1)));
wire [39:0] t6; assign t6 = {<<8{a2}};
always_ff @(posedge clk) o1 <= (((8'sd5 & a4) + (a2 * a5)) * a5[8:3]);
always_comb if (((a5 * a2) && (64'd2 | a2))) o2 = (32'hffffffff ** a2); else o2 = {a5, a1};
wire [8:0] t9; assign t9 = {<<16{a5}};
always_comb if (((a2 | a4) >>> a3)) o3 = (!a4 ? (a0 << 64) : (a0 * w0)); else o3 = ($unsigned(w0) > (a3 >> -1));
wire [99:0] t11; assign t11 = {<<3{a3}};
wire [30:0] t12; assign t12 = {<<32{a1}};
wire [30:0] t13; assign t13 = {<<16{a1}};
wire [39:0] t14; assign t14 = {<<57{w0}};
always_ff @(posedge clk) o4 <= (((1'b1 >>> a5) | (a1 ** a5)) + (9'(w1) | (a2 != a5)));
wire [39:0] t16; assign t16 = {<<27{w0}};
wire [31:0] t17; assign t17 = {<<8{w2}};
wire [31:0] t18; assign t18 = {<<32{w2}};
always_comb if (8'((a1 ^ w2))) o5 = ((a4 | 2) ? -(-1) : t17); else o5 = (t18 | (64'h8000000000000000 ** a3));
wire [31:0] t20; assign t20 = {<<40{w2}};
wire [39:0] t21; assign t21 = {<<16{a2}};
always_comb case ((w2 & 1'b1)) 64'd2: o6 = ((a5 & w2) ? (w1 << a5) : t21); a4: o6 = {w2, a2}; default: o6 = {1{a3}}; endcase
endmodule
