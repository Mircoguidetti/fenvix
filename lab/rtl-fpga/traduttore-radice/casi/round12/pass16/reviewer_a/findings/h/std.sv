module sx(input [7:0] x, output [7:0] y); assign y = x; endmodule
module so(input [3:0] x, output signed [3:0] y); assign y = x; endmodule
module t_std(input clk, input [7:0] a, output [31:0] o, output logic [7:0] m1, output reg [7:0] m2);
 wire signed [3:0] n = 4'b1111 ^ {4{a[7]}}; wire [7:0] p1; sx u1(.x(n), .y(p1)); wire [7:0] p2; so u2(.x(4'hf), .y(p2)); wire signed [2:0] sh = -3'sd1; wire [7:0] u = 8'hff; byte b; assign b = 8'h80;
 logic c1, c2, c3; always_comb begin case (n) 8'hff: c1 = 1; default: c1 = 0; endcase case (n) 8'shff: c2 = 1; default: c2 = 0; endcase c3 = n inside {[-2:0]}; end
 assign o[0] = p1 == 8'hff;             // signed expression to a wider port: sign extension
 assign o[1] = p2 == 8'hff;             // signed output port to a wider wire
 assign o[2] = (8'h80 >> sh) == 1;      // the amount is unsigned: 7
 assign o[3] = !(u == -1);              // 32 bits
 assign o[4] = u == '1;
 assign o[5] = !c1;                     // unsigned item: 0x0f against 0xff
 assign o[6] = c2;
 assign o[7] = c3;
 assign o[8] = (b >>> 1) == 8'shc0;
 assign o[9] = (b / 8'd2) == 32'h40;    // unsigned division
 assign o[10] = (n + 4'd1) == 0 ? 0 : 1; // 32 bits because of the 0? no: 0 is 32 bits, so 15 + 1 = 16
 assign o[11] = ((n + 4'sd1) == 0);     // all signed: 0
 assign o[12] = (a[0] ? n : 8'd0) == (a[0] ? 8'h0f : 8'h00); // one side unsigned: no sign extension
 assign o[13] = 6'(n) == 6'h3f;
 assign o[14] = signed'(4'hf) == -1;
 assign o[15] = {n} == 4'hf && !({n} == -1);
 assign o[16] = n[3:0] > 5;
 assign o[17] = -7 / 2 == -3 && -7 % 3 == -1 && 7 % -3 == 1;
 assign o[18] = (4'd8 + 4'd8) == 16;    // 16 is 32 bits
 assign o[19] = !((4'd8 + 4'd8) == 5'd15) && ((4'd8 + 4'd8) >> 1) == 8;
 assign o[20] = ({4'd8 + 4'd8}) == 0;
 assign o[21] = -4'd1 / 2 == 32'h7fffffff;
 assign o[22] = 3 ** 2 ** 2 == 81;      // left to right
 assign o[23] = (1 < 2 < 1) == 0 && (5 > 4 > 3) == 0;
 assign o[24] = !0 == 1 && ~1'b1 == 32'hfffffffe;
 assign o[25] = (2 | 1 == 1) == 3 && (6 & 3 == 3) == 0;
 assign o[26] = ^4'b0111 && ~&4'b0111 && !(~|4'b0111);
 assign o[27] = $signed(4'b1000) >>> 2 == -2 && ($signed(4'b1000) >>> 2) + 4'd0 == 4'b0010;
 assign o[28] = $bits(n + 8'd1) == 8 && $bits({n, u}) == 12;
 assign o[29] = (a - a - 8'd1) >> 4 == 32'h0fffffff;
 assign o[30] = &(8'(a - a - 1));
 assign o[31] = 1'b1 + 1'b1 == 2'b10;
 assign m1 = 0; reg [7:0] w = 5; always @* w = 7; assign m2 = w;
endmodule
