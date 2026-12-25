//C clk=2
module c736000000(input clk, input [3:0] a, b, c, output [11:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = 4'd0; f1 = ((y == 5) ? 4'd15 : {4{(y == 15)}}); begin : blk2 f1[2] = f1[3]; for (int i3 = 0; i3 < 3; i3++) begin begin : blk4  end if (t[1]) begin t = x; disable blk2; end if ((t < t)) return x; end for (int i5 = 0; i5 < 4; i5++) begin t[2] = (t < y); f1 = (4'd15 - x); end end f1 = ((f1 < y) ? (y[1] ? y : x) : (4'd12 | y)); endfunction
 logic [3:0] q6; assign q6 = f1(((b & 4'd0) ^ (a & c)), (c[2] ? ((b < a) ? a : a) : {4{a[1]}}));
 logic [3:0] q7, t8; always_comb begin q7 = ((c & 4'd0) - 4'd15); t8 = 4'd15; q7[2] = t8[0]; t8[3] = (^q7); for (int i9 = 0; i9 < 4; i9++) begin if (!q7[1]) begin q7 = b; break; end if (c[1]) begin if ((q7 == 3)) begin if (a[3]) continue; if (q7[3]) begin t8[i9 % 4] = (b < a); end else begin q7 = a; q7[0] = q6[2]; t8 = a; end end else begin t8[1] = b[3]; if ((c < q6)) break; end end if ((q7 == 15)) begin if ((a < b)) begin if ((^a)) begin t8[i9 % 4] = a[2]; t8[3] = b[1]; end t8 = (q6 - ((^a) ? a : t8)); end begin : blk10 if ((b == 11)) break; t8[i9 % 4] = a[1]; end end else begin if ((^q7)) begin t8 = q6; break; end t8[i9 % 4] = t8[3]; if ((b == 15)) begin if (q7[3]) begin q7 = (t8[0] ? b : (q6 - a)); end end end end if ((^c)) begin for (int i11 = 0; i11 < 3; i11++) begin q7 = a; if (!q7[1]) begin  end if ((q7 < q6)) begin t8 = (a + 4'd15); continue; end end t8[2] = b[1]; end else begin if (!q7[2]) begin begin : blk12 q7 = 4'd15; q7 = a; end begin : blk13  end end if ((a < a)) begin if ((^q6)) begin  end q7 = c; end else begin t8 = ((c & b) | (a - a)); if ((c < q7)) begin if ((q6 < t8)) begin t8 = c; q7[3] = q6[0]; end else begin t8 = (b + (4'd15 & q6)); end end end end end
 assign o = {q6, q7, t8};
endmodule

//C clk=2
module c736000001(input clk, input [3:0] a, b, c, output [11:0] o);
 logic [3:0] q1, t2; always_comb begin q1 = (c[3] ? 4'd0 : b); t2 = (c[3] ? (!b[1] ? 4'd0 : a) : c); for (int i3 = 0; i3 < 2; i3++) begin if ((t2 < q1)) begin if ((^q1)) break; end end end
 function automatic [3:0] f4(input [3:0] x, input [3:0] y); logic [3:0] t; t = (x ^ (y[1] ? x : y)); f4 = (4'd15 | y); t = {4{!t[0]}}; endfunction
 logic [3:0] q5; assign q5 = f4(4'd0, c);
 assign o = {q1, t2, q5};
endmodule

//C clk=2
module c736000002(input clk, input [7:0] a, b, c, output [7:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = x; f1 = y; f1 = x; begin : blk2 begin : blk3 begin : blk4 if ((^t)) begin f1 = x; return x; end if (x[4]) begin t = (f1 & {8{(^x)}}); return x; end if (!t[2]) begin t = {8{t[5]}}; disable blk3; end end t = (f1 | f1); end end endfunction
 logic [7:0] q5; assign q5 = f1({8{(b == 206)}}, ({8{(a == 118)}} & a));
 assign o = {q5};
endmodule

//C clk=2
module c736000003(input clk, input [1:0] a, b, c, output [7:0] o);
 function automatic [1:0] f1(input [1:0] x, input [1:0] y); logic [1:0] t; t = 2'd0; f1 = ((x < x) ? x : 2'd3); if ((^f1)) return t; endfunction
 logic [1:0] q2; always_ff @(posedge clk) q2 <= f1((2'd3 | ((a < b) ? a : q2)), b);
 function automatic [1:0] f3(input [1:0] x, input [1:0] y); logic [1:0] t; t = y; f3 = x; t[1] = (f3 < t); t = ((f3 | f3) | ((t == 3) ? t : t)); if ((f3 == 2)) begin t[0] = (^f3); end endfunction
 logic [1:0] q4; always_ff @(posedge clk) q4 <= f3(q4, ((b & a) | a));
 logic [1:0] q5, t6; always_comb begin q5 = ((2'd0 + 2'd3) & a); t6 = b; q5[1] = (^t6); q5 = t6; for (int i7 = 0; i7 < 4; i7++) begin if (!b[0]) begin q5 = q4; continue; end t6 = 2'd3; end end
 assign o = {q2, q4, q5, t6};
endmodule

//C clk=2
module c736000004(input clk, input [3:0] a, b, c, output [15:0] o);
 logic [3:0] q1, t2; always_ff @(posedge clk) begin t2 <= c; if (c[1]) begin if (!c[0]) begin begin : blk3 if ((c < q1)) disable blk3; t2[1] <= a[3]; q1[3] <= (b == 10); end if (t2[3]) begin t2[2] <= !q1[1]; q1[3] <= a[3]; end t2 <= a; end else begin if ((a < a)) begin q1 <= 4'd0; end else begin if (t2[0]) begin t2[0] <= (^b); q1[2] <= (q1 == 14); end else begin t2 <= c; q1 <= ((a ^ a) & {4{(q1 == 11)}}); end q1[2] <= (^q1); end begin : blk4 t2 <= (!c[1] ? a : (b & q1)); q1[3] <= c[0]; end begin : blk5 if ((b == 4)) disable blk5; end end for (int i6 = 0; i6 < 2; i6++) begin begin : blk7 if ((c == 11)) begin t2[i6 % 4] <= b[0]; q1[i6 % 4] <= (a == 7); t2[i6 % 4] <= (b == 2); end else begin q1[0] <= (c < a); end if ((^q1)) begin t2[3] <= (q1 < q1); t2[i6 % 4] <= !b[3]; t2[i6 % 4] <= t2[1]; end end end if ((q1 == 7)) begin begin : blk8 if (!a[1]) begin q1 <= ((q1 & b) & q1); q1[0] <= !t2[1]; t2[2] <= !q1[2]; end else begin t2[3] <= t2[3]; end t2[0] <= (q1 == 6); end end end else begin if ((^b)) begin q1 <= c; t2 <= 4'd15; end end t2[3] <= t2[3]; end
 logic [3:0] q9, t10; always_comb begin q9 = c; t10 = ((^q1) ? b : (c ^ b)); t10[1] = (t10 == 8); for (int i11 = 0; i11 < 3; i11++) begin q9 = 4'd15; end end
 assign o = {q1, t2, q9, t10};
endmodule

//C clk=2
module c736000005(input clk, input [1:0] a, b, c, output [11:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; if (!x[1]) begin y = ({2{y[0]}} - y); end if (y[1]) begin if ((z == 3)) begin if ((^x)) return; if ((y == 2)) return; if ((z < y)) begin y[1] = (^z); if (!x[0]) return; if (z[0]) return; end else begin if ((z == 3)) begin y = (x & x); z = (y ^ x); y[1] = x[1]; end z = x; end end if ((x == 0)) begin if (y[0]) return; z = 2'd0; z = 2'd1; end else begin y[1] = (x == 0); begin : blk4 if ((^y)) begin y[0] = (y == 2); end else begin z[0] = !x[0]; z[0] = !y[1]; end if (y[1]) disable blk4; end begin : blk5 if ((^y)) return; if (z[1]) begin z = z; end if (x[1]) begin y[0] = !z[0]; z = (x[0] ? z : 2'd0); end end end end else begin y[1] = (z == 1); if ((y == 2)) return; end endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3(((b < b) ? ((b < b) ? 2'd3 : a) : b), q1, t2); end
 logic [1:0] q6, t7; always_comb begin q6 = q1; t7 = b; if (t7[1]) begin for (int i8 = 0; i8 < 2; i8++) begin q6[i8 % 2] = q6[0]; begin : blk9 if (!t7[1]) disable blk9; q6[i8 % 2] = t7[0]; if (t7[1]) begin t7 = t7; continue; end end t7[i8 % 2] = !q1[0]; end if (q1[0]) begin begin : blk10 if (q6[1]) begin q6[0] = (q1 < q1); q6[1] = !t2[1]; t7 = c; end if ((b == 0)) disable blk10; if ((a < q6)) disable blk10; end end else begin begin : blk11 q6[0] = c[1]; if (a[1]) begin t7 = (q1 + (t7 + q6)); q6[0] = q6[1]; end else begin t7 = a; end if ((q6 < t2)) begin t7 = b; q6[0] = t2[1]; end else begin t7[0] = (t2 == 0); t7[1] = (q6 < q6); end end end t7 = (t7 & a); end end
 logic [1:0] q12, t13; always_comb begin q12 = (a | (q6 & t2)); t13 = 2'd2; if ((b == 3)) begin t13[0] = a[0]; q12[1] = (a == 1); if (t13[1]) begin begin : blk14 q12 = 2'd3; end if (!q1[1]) begin q12[1] = q1[1]; end else begin q12[1] = (q12 == 1); end end end begin : blk15 begin : blk16 if (!c[1]) begin if ((^b)) begin q12[1] = !q1[0]; end else begin q12[1] = q12[0]; end t13 = {2{t2[1]}}; end begin : blk17 t13[1] = (a < q6); end end t13[0] = (^q1); end end
 assign o = {q1, t2, q6, t7, q12, t13};
endmodule

//C clk=2
module c736000006(input clk, input [7:0] a, b, c, output [23:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = {8{(x == 107)}}; f1 = y; t[4] = x[6]; if (!y[7]) begin if ((x == 206)) begin begin : blk2 if (y[1]) return x; end t[5] = (y == 73); end t[5] = (^t); end if (!y[0]) begin if ((x == 150)) begin t = ((x ^ t) - (t - 8'd0)); return {8{x[7]}}; end end endfunction
 logic [7:0] q3; assign q3 = f1(b, {8{b[1]}});
 task automatic tk6(input [7:0] x, output [7:0] y, inout [7:0] z); y = x; if ((^x)) begin if (x[6]) return; if (z[1]) return; begin : blk7 z = x; y = x; end end begin : blk8 z = x; if (!z[7]) begin if ((x < x)) return; if (y[4]) begin if (x[7]) begin z = (z ^ (x + z)); y = ((y ^ x) + (y ^ x)); y[7] = x[2]; end if ((x < y)) begin z = ((y - y) + 8'd143); y = (((z < y) ? z : 8'd0) ^ 8'd35); end else begin y = x; z = z; end end if ((^z)) return; end begin : blk9 if (y[0]) begin if (x[1]) begin y = y; z = ((x & x) ^ {8{(^x)}}); end else begin z[3] = !x[6]; end end else begin  end if (y[5]) begin z[2] = (y < z); if ((z == 244)) disable blk8; end else begin if ((y < z)) begin y[6] = (^y); y[0] = (y == 207); end else begin y[2] = z[2]; z = y; end if ((y < y)) begin y = (z[3] ? z : (z | 8'd164)); disable blk8; end z[3] = (z < x); end end end endtask logic [7:0] q4, t5; always_ff @(posedge clk) begin tk6(a, q4, t5); end
 assign o = {q3, q4, t5};
endmodule

//C clk=2
module c736000007(input clk, input [3:0] a, b, c, output [11:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = {4{(^x)}}; f1 = ((y == 12) ? ((x < y) ? y : x) : ((^y) ? x : x)); for (int i2 = 0; i2 < 3; i2++) begin if ((y < x)) continue; t[1] = (t == 11); if ((t == 14)) begin if (!x[3]) begin f1[i2 % 4] = f1[2]; t[i2 % 4] = f1[1]; end if ((^y)) begin  end if ((f1 == 14)) begin f1 = y; if (y[2]) begin t = (f1 ^ x); return x; end end else begin t = x; end end end begin : blk3 if (x[3]) begin if ((^x)) begin f1 = 4'd0; disable blk3; end end end if (f1[1]) begin if ((f1 == 15)) begin if ((x == 5)) begin f1 = 4'd15; return t; end if (t[2]) begin if ((y < y)) begin f1 = t; end else begin f1 = t; f1 = ((x == 3) ? (t - y) : t); f1 = {4{!t[1]}}; end if (x[1]) return x; end else begin  end if ((y < t)) return x; end f1[0] = y[1]; f1[1] = (^f1); end else begin f1[2] = !t[0]; f1 = (x + f1); t[3] = (^y); end endfunction
 logic [3:0] q4; assign q4 = f1(b, (4'd0 + b));
 task automatic tk7(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; z[3] = y[2]; if (!y[0]) begin z[0] = y[0]; if (y[1]) begin if (!y[1]) begin if (y[2]) begin z = (z - x); end end z = {4{(^x)}}; end else begin z = y; if ((x == 2)) begin if (z[1]) begin y[0] = (y == 8); y = 4'd0; y[2] = !y[1]; end if ((x < x)) begin y[1] = z[0]; end else begin y[2] = (^z); z = x; end end else begin z = (((z < z) ? 4'd0 : y) - x); if ((z == 4)) begin z[0] = (z < z); y[2] = (y == 8); z = x; end else begin y[0] = x[2]; end end y = (4'd0 + y); end end if (!z[0]) begin if (y[3]) return; end endtask logic [3:0] q5, t6; always_ff @(posedge clk) begin tk7(b, q5, t6); end
 assign o = {q4, q5, t6};
endmodule

//C clk=2
module c736000008(input clk, input [3:0] a, b, c, output [3:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = y; f1 = 4'd0; if (!y[3]) begin if (!f1[1]) begin if (!t[3]) begin if ((y < y)) begin t[1] = (y < f1); t[0] = x[0]; end end else begin  end end t[0] = y[2]; end t = ((f1 + x) - (t + t)); endfunction
 logic [3:0] q2; always_ff @(posedge clk) q2 <= f1(((c | c) ^ a), 4'd6);
 assign o = {q2};
endmodule

//C clk=2
module c736000009(input clk, input [7:0] a, b, c, output [15:0] o);
 logic [7:0] q1, t2; always_comb begin q1 = ((^a) ? c : (8'd255 - b)); t2 = ((c < c) ? a : (c ^ a)); for (int i3 = 0; i3 < 3; i3++) begin begin : blk4 q1 = ((c < b) ? 8'd134 : {8{c[2]}}); q1 = ((^t2) ? c : 8'd255); end t2[i3 % 8] = !c[7]; if (b[6]) begin if (b[3]) begin q1 = c; break; end begin : blk5 if (t2[5]) begin t2[1] = q1[4]; end if ((^b)) begin t2[3] = (t2 < c); q1[i3 % 8] = t2[0]; t2 = {8{(a == 98)}}; end else begin t2 = c; t2 = 8'd0; t2 = a; end if ((a < q1)) break; end end end end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000011(input clk, input [1:0] a, b, c, output [5:0] o);
 logic [1:0] q1, t2; always_ff @(posedge clk) begin for (int i3 = 0; i3 < 2; i3++) begin begin : blk4 if ((b == 0)) begin q1 <= b; if ((^t2)) begin t2 <= ((t2 == 1) ? b : (b + c)); q1[i3 % 2] <= c[0]; q1[i3 % 2] <= a[1]; end else begin t2 <= ((q1 | b) + a); q1[i3 % 2] <= b[1]; q1 <= 2'd3; end end q1[i3 % 2] <= (b < a); end q1[i3 % 2] <= (^c); q1 <= (!t2[0] ? q1 : c); end q1[0] <= (b == 0); t2 <= (b - 2'd3); for (int i5 = 0; i5 < 3; i5++) begin q1[1] <= !t2[0]; end end
 function automatic [1:0] f6(input [1:0] x, input [1:0] y); logic [1:0] t; t = 2'd3; f6 = (((^y) ? 2'd0 : 2'd0) | (x - x)); if ((f6 < y)) begin begin : blk7 f6 = x; end t = {2{(x < t)}}; f6[0] = (^y); end if (f6[1]) begin t[0] = (x < t); for (int i8 = 0; i8 < 3; i8++) begin t[1] = y[1]; end end else begin if ((^f6)) return t; if (y[1]) return x; end endfunction
 logic [1:0] q9; always_ff @(posedge clk) q9 <= f6(2'd3, 2'd3);
 assign o = {q1, t2, q9};
endmodule

//C clk=2
module c736000012(input clk, input [1:0] a, b, c, output [11:0] o);
 logic [1:0] q1, t2; always_ff @(posedge clk) begin t2[1] <= (b == 3); for (int i3 = 0; i3 < 3; i3++) begin begin : blk4 begin : blk5 t2 <= a; if (!t2[1]) begin q1 <= (2'd3 + 2'd0); end end q1 <= q1; end t2[0] <= (^b); end q1[0] <= t2[0]; for (int i6 = 0; i6 < 4; i6++) begin t2 <= ((q1 == 0) ? (q1 | c) : (c[0] ? a : c)); end end
 logic [1:0] q7, t8; always_ff @(posedge clk) begin q7 <= 2'd3; if (b[1]) begin for (int i9 = 0; i9 < 3; i9++) begin begin : blk10 if ((q7 == 1)) begin t8[0] <= t8[1]; q7[i9 % 2] <= t2[0]; end end end t8[0] <= !t2[0]; end end
 task automatic tk13(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; if (!z[1]) begin for (int i14 = 0; i14 < 3; i14++) begin begin : blk15 y[0] = (z < y); end end y = x; end else begin if ((x < z)) begin y = ((z == 2) ? z : {2{x[0]}}); return; end y[1] = !z[1]; end z[1] = (x == 2); z[1] = (^z); endtask logic [1:0] q11, t12; always_ff @(posedge clk) begin tk13(q1, q11, t12); end
 assign o = {q1, t2, q7, t8, q11, t12};
endmodule

//C clk=2
module c736000013(input clk, input [1:0] a, b, c, output [7:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; if (!z[1]) begin begin : blk4 z[1] = z[1]; z[1] = y[0]; y[1] = (z < y); end if ((x < z)) begin y = z; y = z; end y[1] = y[0]; end if ((z < x)) begin if (z[1]) begin z[1] = !y[1]; if ((x < z)) begin if ((z == 1)) begin y = (y | (z - z)); z[1] = z[0]; end if ((z == 3)) begin z = y; end z[1] = (x < x); end else begin z[0] = y[0]; if (z[1]) begin y = x; return; end end begin : blk5 if (z[0]) disable blk5; end end end z[0] = !y[1]; if (x[1]) begin y[0] = (z < y); end else begin begin : blk6 if ((^y)) begin y = (y[1] ? (x ^ x) : (x[1] ? z : z)); end y[1] = x[0]; if (z[0]) begin if ((^z)) begin y = z; z[1] = z[0]; end z[0] = (z < z); end end begin : blk7 z = x; begin : blk8 y[1] = (^z); if (y[0]) disable blk7; end end if (z[0]) return; end endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3({2{b[0]}}, q1, t2); end
 task automatic tk11(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; for (int i12 = 0; i12 < 2; i12++) begin if (y[0]) begin begin : blk13 if (!x[0]) begin z[0] = (^z); y[i12 % 2] = (^z); end else begin y[0] = x[0]; end y = y; end if ((x < x)) begin z = x; break; end if ((y < z)) begin z = 2'd0; y = 2'd0; end end if (x[0]) begin z = (z & (x - x)); break; end z = 2'd0; end if (y[0]) begin if (z[1]) begin if (y[1]) begin if (z[0]) begin y[1] = (^z); y[0] = y[0]; z = x; end if ((z < y)) begin z[1] = x[1]; end else begin y = 2'd3; z[0] = (z == 3); y = {2{!z[1]}}; end z = x; end else begin if ((z < x)) begin z[0] = (x < z); z[1] = (z < x); y = x; end else begin y[1] = (^x); y = ({2{(^x)}} & (2'd1 & x)); end z[1] = (^z); end z = (z[0] ? (z & y) : 2'd0); end else begin if ((x < y)) begin z = {2{(z == 1)}}; return; end z[1] = y[1]; z[1] = y[1]; end if ((^z)) begin if ((^y)) begin z = (x[1] ? y : (y + z)); end if ((x < x)) begin z = (z - (2'd3 & z)); end else begin  end if ((x == 2)) begin z = z; return; end end else begin z[0] = y[0]; z[0] = (^z); if (!y[1]) return; end if ((^z)) begin if ((z < x)) begin y = ({2{(^x)}} | {2{y[0]}}); return; end if (y[0]) begin y = {2{y[0]}}; if (z[1]) begin z = (!y[0] ? {2{(z < y)}} : ((z < x) ? z : x)); return; end end else begin z[1] = y[0]; end end else begin if (!y[0]) begin if (x[1]) return; end if ((z == 1)) begin if (x[1]) begin y = x; z[1] = (^y); y = (x + y); end z[1] = x[1]; end y[1] = x[1]; end end else begin for (int i14 = 0; i14 < 2; i14++) begin if (z[0]) begin  end else begin if ((y < y)) begin y = 2'd3; continue; end end end end endtask logic [1:0] q9, t10; always_ff @(posedge clk) begin tk11(((a == 2) ? (b - a) : c), q9, t10); end
 assign o = {q1, t2, q9, t10};
endmodule

//C clk=2
module c736000014(input clk, input [1:0] a, b, c, output [5:0] o);
 logic [1:0] q1, t2; always_comb begin q1 = ((a + b) + (b[0] ? c : 2'd3)); t2 = a; begin : blk3 t2 = c; q1 = ((b == 1) ? (b[0] ? a : q1) : (b + t2)); end for (int i4 = 0; i4 < 2; i4++) begin for (int i5 = 0; i5 < 2; i5++) begin begin : blk6 if (q1[0]) begin q1[1] = q1[1]; t2 = c; t2[1] = !a[1]; end else begin q1 = c; t2[i5 % 2] = t2[0]; end if ((^a)) begin q1 = t2; t2 = a; q1 = 2'd1; end else begin q1 = ((^t2) ? (2'd3 - 2'd3) : 2'd3); end if ((c == 0)) begin t2 = q1; end end if ((b < c)) begin if (b[0]) break; end else begin if (!c[0]) begin q1[1] = (^c); end if ((^c)) begin q1[i5 % 2] = (^c); t2 = 2'd3; end end end t2 = (q1[0] ? {2{!a[0]}} : (t2 & q1)); for (int i7 = 0; i7 < 2; i7++) begin q1 = (t2 & (b + a)); begin : blk8 q1[1] = (c < t2); end end end for (int i9 = 0; i9 < 2; i9++) begin for (int i10 = 0; i10 < 4; i10++) begin q1[i10 % 2] = (^c); if ((q1 < t2)) begin q1 = b; if ((b == 0)) begin q1 = c; continue; end end else begin if ((a < c)) continue; t2[0] = c[0]; q1[i10 % 2] = !c[1]; end end t2 = (b ^ (b + c)); end end
 function automatic [1:0] f11(input [1:0] x, input [1:0] y); logic [1:0] t; t = 2'd3; f11 = x; if ((f11 < t)) begin if ((f11 == 0)) return t; if ((x < x)) begin t = (t[0] ? (2'd2 & f11) : y); if ((y < x)) return t; f11 = t; end end else begin if (f11[0]) begin f11 = x; return x; end f11[0] = (t < t); if (!t[1]) begin if (x[0]) begin if (t[1]) return x; end if ((x < f11)) begin f11 = f11; return t; end t = 2'd0; end end endfunction
 logic [1:0] q12; assign q12 = f11(((2'd0 - t2) | c), b);
 assign o = {q1, t2, q12};
endmodule

//C clk=2
module c736000015(input clk, input [1:0] a, b, c, output [3:0] o);
 logic [1:0] q1, t2; always_ff @(posedge clk) begin if (b[1]) begin q1 <= b; for (int i3 = 0; i3 < 4; i3++) begin begin : blk4 if (a[0]) continue; if (!q1[0]) continue; q1 <= 2'd0; end if ((^a)) begin q1 <= 2'd3; break; end end end begin : blk5 if ((a == 3)) disable blk5; q1[1] <= (^t2); end q1[0] <= (b < t2); for (int i6 = 0; i6 < 4; i6++) begin if (!a[0]) begin begin : blk7 q1[i6 % 2] <= b[0]; end if ((a < q1)) begin t2 <= a; end end end end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000016(input clk, input [3:0] a, b, c, output [7:0] o);
 task automatic tk3(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; if ((x < y)) return; y = x; endtask logic [3:0] q1, t2; always_ff @(posedge clk) begin tk3({4{(b < c)}}, q1, t2); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000017(input clk, input [3:0] a, b, c, output [7:0] o);
 logic [3:0] q1, t2; always_comb begin q1 = (c + (a - b)); t2 = {4{b[3]}}; for (int i3 = 0; i3 < 4; i3++) begin q1[i3 % 4] = t2[1]; for (int i4 = 0; i4 < 2; i4++) begin q1[i4 % 4] = c[3]; q1[i4 % 4] = (^t2); end q1 = ({4{(b < b)}} | c); end for (int i5 = 0; i5 < 4; i5++) begin for (int i6 = 0; i6 < 3; i6++) begin t2 = t2; if ((^c)) break; end q1[i5 % 4] = (^b); end t2 = (b[0] ? 4'd0 : (q1 + a)); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000018(input clk, input [3:0] a, b, c, output [19:0] o);
 task automatic tk3(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; if (z[1]) begin for (int i4 = 0; i4 < 3; i4++) begin if (!x[2]) begin z = (y[2] ? (4'd12 + x) : (x - 4'd0)); return; end end if ((z == 0)) return; end endtask logic [3:0] q1, t2; always_ff @(posedge clk) begin tk3(((b ^ a) | (b ^ a)), q1, t2); end
 function automatic [3:0] f5(input [3:0] x, input [3:0] y); logic [3:0] t; t = y; f5 = x; t[3] = (f5 < t); if ((t == 2)) begin t[1] = t[0]; if (y[0]) begin if (y[2]) begin t = 4'd0; return x; end if ((^y)) begin f5 = t; return t; end end end if (x[3]) return x; endfunction
 logic [3:0] q6; assign q6 = f5(t2, ((a == 11) ? ((a < t2) ? c : a) : 4'd1));
 logic [3:0] q7, t8; always_comb begin q7 = q6; t8 = q6; begin : blk9 t8 = 4'd0; end for (int i10 = 0; i10 < 4; i10++) begin begin : blk11 t8 = 4'd0; if (t2[3]) begin q7 = {4{(t2 == 7)}}; if ((b == 2)) begin t8[i10 % 4] = (q6 == 4); q7[0] = b[3]; end else begin t8[i10 % 4] = t8[1]; end end else begin if ((^c)) begin t8[i10 % 4] = (t2 < q1); end if ((q7 == 6)) begin q7[i10 % 4] = (b < a); end else begin q7 = {4{(^q6)}}; q7[i10 % 4] = !t2[2]; t8 = 4'd1; end t8 = t2; end end t8[1] = b[0]; end for (int i12 = 0; i12 < 3; i12++) begin if (q1[3]) begin if ((^c)) begin t8 = ((q1 < q6) ? t2 : (a ^ q1)); if ((q1 < q7)) begin t8[i12 % 4] = b[2]; end t8[0] = q7[1]; end else begin if ((c < q7)) begin q7[i12 % 4] = (t2 == 4); q7 = (b[2] ? q6 : q7); t8[1] = a[3]; end t8 = (b ^ (q1 - t8)); end end for (int i13 = 0; i13 < 3; i13++) begin q7 = 4'd15; if ((q6 < b)) begin t8 = ((q6 == 11) ? c : (b + b)); continue; end if (c[2]) begin if (c[0]) break; end end end if (t2[1]) begin t8 = q7; if (q6[1]) begin q7 = 4'd15; t8[2] = !t2[1]; end else begin begin : blk14 if (t8[0]) disable blk14; end end for (int i15 = 0; i15 < 4; i15++) begin if ((t2 < a)) begin q7[i15 % 4] = (q6 == 14); end begin : blk16 q7[0] = t2[3]; end if (q1[0]) begin q7[i15 % 4] = (b < b); end else begin t8[2] = q6[0]; end end end else begin for (int i17 = 0; i17 < 2; i17++) begin q7[i17 % 4] = (^q7); end begin : blk18 if ((c < t2)) begin if ((^b)) begin t8[0] = (a == 15); q7[2] = (b < a); end else begin q7 = ((c - q1) ^ (t2 + a)); t8 = 4'd7; end if ((^t8)) begin q7[1] = (b == 15); q7[1] = (c == 2); end else begin q7 = b; t8[1] = !t8[2]; end if ((^b)) begin q7[0] = a[2]; end else begin q7[3] = !a[1]; end end else begin if (q1[1]) begin t8 = q1; disable blk18; end if (b[0]) begin q7 = ((q6 + t2) & q1); t8[0] = (^c); t8[2] = (t8 < c); end end if ((^q1)) begin t8 = ((^q1) ? b : (b - a)); disable blk18; end q7[2] = (^b); end end end
 assign o = {q1, t2, q6, q7, t8};
endmodule

//C clk=2
module c736000019(input clk, input [1:0] a, b, c, output [9:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; if ((^y)) begin y = x; if ((z < x)) begin z = z; return; end for (int i4 = 0; i4 < 2; i4++) begin if (x[1]) return; y = (z - 2'd3); end end z = ((x & y) - (z | y)); if ((y < x)) begin if ((^y)) begin z = 2'd3; return; end if ((x < y)) begin if (x[0]) return; if ((^z)) begin y = x; return; end end end else begin if (!y[1]) begin if (z[1]) return; end end if (!y[0]) begin z = 2'd2; return; end endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3(((b < a) ? 2'd2 : b), q1, t2); end
 function automatic [1:0] f5(input [1:0] x, input [1:0] y); logic [1:0] t; t = x; f5 = x; if (x[1]) begin if ((^t)) begin t[0] = !x[0]; if ((^t)) return t; if ((^y)) begin if (f5[0]) return x; if ((t == 0)) return (2'd0 - y); end end end f5[1] = y[0]; f5 = y; endfunction
 logic [1:0] q6; assign q6 = f5(2'd3, ((t2 == 2) ? b : (2'd0 ^ b)));
 logic [1:0] q7, t8; always_ff @(posedge clk) begin t8[1] <= (a == 2); if ((^q7)) begin for (int i9 = 0; i9 < 3; i9++) begin if ((q6 < q6)) begin q7 <= a; continue; end if ((^q7)) continue; end q7[1] <= (^b); end end
 assign o = {q1, t2, q6, q7, t8};
endmodule

//C clk=2
module c736000020(input clk, input [7:0] a, b, c, output [15:0] o);
 task automatic tk3(input [7:0] x, output [7:0] y, inout [7:0] z); y = x; if (y[1]) return; for (int i4 = 0; i4 < 4; i4++) begin if (y[1]) begin if ((^x)) begin z = x; continue; end if ((^y)) begin y = ((z == 124) ? z : (8'd255 | 8'd89)); if ((z == 118)) begin z[6] = !x[3]; end end end if ((^y)) begin z[1] = !z[7]; end else begin z = {8{z[5]}}; y[i4 % 8] = (^y); if ((x < z)) begin if (!x[5]) begin z[i4 % 8] = (^x); z[i4 % 8] = (x < y); end else begin y[0] = (^y); end z[6] = !x[0]; end else begin if (x[6]) begin z = z; continue; end end end end if (z[1]) begin for (int i5 = 0; i5 < 3; i5++) begin begin : blk6  end if (x[2]) begin if ((z < y)) begin y[2] = (z < z); z = ((8'd37 | x) + (x ^ z)); end else begin z = (z[1] ? x : (x & y)); z[2] = (^x); z[4] = (^z); end if (z[3]) return; end else begin if ((z == 80)) continue; if (y[0]) begin y = (((z == 112) ? z : y) ^ y); continue; end if (z[2]) begin y = z; return; end end end end begin : blk7 if (z[3]) disable blk7; y = (!y[2] ? y : 8'd0); if ((x == 91)) begin if ((z < x)) begin if ((x < x)) begin z[3] = !x[3]; y = x; end if (!x[3]) begin z = x; disable blk7; end end end end endtask logic [7:0] q1, t2; always_ff @(posedge clk) begin tk3(b, q1, t2); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000021(input clk, input [1:0] a, b, c, output [7:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; for (int i4 = 0; i4 < 4; i4++) begin if (x[1]) break; end if (!z[0]) begin y = x; end else begin y[0] = y[0]; if ((y == 1)) begin if (y[1]) begin if (z[0]) begin y = ((x | 2'd3) & 2'd3); return; end end if (y[0]) return; y = x; end z[1] = !y[0]; end endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3(((b | a) + ((a < c) ? c : b)), q1, t2); end
 logic [1:0] q5, t6; always_ff @(posedge clk) begin if ((q5 == 2)) begin begin : blk7 if ((a < t6)) disable blk7; if ((t6 < q5)) disable blk7; begin : blk8 if (!q1[0]) disable blk8; if ((c < b)) begin q5[1] <= !t6[0]; end end end end if (q5[1]) begin q5[1] <= (a < q1); t6 <= t2; q5[0] <= t2[0]; end end
 assign o = {q1, t2, q5, t6};
endmodule

//C clk=2
module c736000022(input clk, input [3:0] a, b, c, output [19:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = 4'd0; f1 = y; f1 = ({4{x[2]}} | y); begin : blk2 f1[0] = t[2]; t = 4'd15; if (y[0]) begin f1[1] = t[3]; end end if (!t[1]) begin for (int i3 = 0; i3 < 4; i3++) begin f1 = 4'd4; if (!x[0]) break; end t = x; end else begin f1 = y; begin : blk4 if ((^y)) begin t = x; return t; end t = 4'd13; end t[2] = (f1 == 6); end if (!f1[1]) begin for (int i5 = 0; i5 < 2; i5++) begin if (x[2]) begin f1 = ({4{x[1]}} | y); t = 4'd2; end else begin if ((^y)) continue; end t[i5 % 4] = y[1]; t = ((4'd0 ^ 4'd0) + 4'd0); end t = 4'd10; if (!x[3]) return t; end endfunction
 logic [3:0] q6; assign q6 = f1(a, ((a[0] ? c : a) & a));
 logic [3:0] q7, t8; always_ff @(posedge clk) begin if (!t8[0]) begin if ((q6 < q6)) begin begin : blk9 if (!b[1]) begin q7 <= (c + q6); disable blk9; end end begin : blk10 if (q7[1]) begin t8[2] <= c[1]; q7[0] <= (b < q6); end end begin : blk11 t8 <= (b[2] ? (q6 + t8) : c); if (b[0]) begin q7[0] <= (b == 4); t8[2] <= (^a); t8[3] <= !q7[2]; end else begin t8[2] <= (c < t8); t8 <= 4'd0; end end end if ((q7 == 3)) begin if ((^c)) begin  end else begin t8[0] <= (^c); end if ((q7 < b)) begin  end end t8 <= ((b - a) - t8); end end
 logic [3:0] q12, t13; always_ff @(posedge clk) begin if (t13[1]) begin for (int i14 = 0; i14 < 2; i14++) begin begin : blk15 if ((^t13)) break; if ((t13 == 6)) begin q12 <= c; q12[0] <= q6[3]; t13[i14 % 4] <= t8[2]; end q12 <= a; end if (b[3]) begin t13 <= t13; end else begin if (!c[3]) continue; q12 <= ((q6 == 8) ? q12 : (a | t8)); end end for (int i16 = 0; i16 < 2; i16++) begin t13[i16 % 4] <= t8[1]; end end else begin if ((b < q7)) begin begin : blk17 if ((b == 14)) disable blk17; if ((^q6)) disable blk17; if ((c == 6)) begin t13 <= (a[0] ? (q7 & q12) : {4{a[1]}}); t13 <= ((a < c) ? (t13 & 4'd15) : (q6 & 4'd14)); t13[3] <= q6[2]; end end q12[1] <= (^q12); end else begin q12 <= 4'd0; end q12 <= ((a == 7) ? (q6 + b) : (q6 | q7)); q12[1] <= q6[0]; end if ((q7 < q7)) begin q12 <= (a[3] ? (c | t8) : 4'd15); t13[3] <= q12[2]; end q12[0] <= (b == 6); end
 assign o = {q6, q7, t8, q12, t13};
endmodule

//C clk=2
module c736000023(input clk, input [1:0] a, b, c, output [7:0] o);
 logic [1:0] q1, t2; always_ff @(posedge clk) begin if (!q1[1]) begin for (int i3 = 0; i3 < 2; i3++) begin if ((q1 < q1)) begin if (b[1]) begin t2[i3 % 2] <= c[0]; t2[i3 % 2] <= b[0]; end if (b[1]) begin t2 <= (2'd3 - (2'd0 - t2)); t2 <= {2{(t2 == 1)}}; t2[1] <= (t2 < c); end end end end if ((a < q1)) begin q1 <= (2'd0 - ((t2 == 2) ? q1 : a)); begin : blk4 q1 <= (c | (!q1[0] ? b : a)); end end else begin q1[1] <= c[0]; for (int i5 = 0; i5 < 2; i5++) begin if (q1[1]) begin q1 <= b; break; end if ((q1 < b)) continue; end end t2 <= {2{!q1[1]}}; end
 logic [1:0] q6, t7; always_comb begin q6 = (t2[0] ? 2'd0 : (2'd3 & a)); t7 = a; for (int i8 = 0; i8 < 3; i8++) begin if (!q1[0]) begin if (a[1]) begin if ((^q1)) begin t7 = c; break; end t7[1] = c[0]; end end else begin if (b[1]) begin t7 = {2{t2[0]}}; end else begin if (c[0]) begin q6 = 2'd3; end else begin t7 = q6; t7[i8 % 2] = (a < t7); end if (!q6[0]) begin t7 = ((!c[0] ? t2 : t2) & 2'd0); t7[0] = t7[1]; t7[i8 % 2] = (^t2); end else begin t7[i8 % 2] = (t7 == 1); t7 = {2{!q6[1]}}; end end begin : blk9 if ((t2 < b)) begin q6[1] = b[0]; q6[i8 % 2] = !q1[0]; end q6 = (b ^ t2); if ((b == 1)) begin q6 = ((2'd0 + t2) | 2'd0); continue; end end end if ((b == 3)) begin q6 = ((t2 - q6) & {2{(q6 < q1)}}); break; end t7[1] = !q6[1]; end q6[0] = !b[0]; q6[1] = t7[0]; end
 assign o = {q1, t2, q6, t7};
endmodule

//C clk=2
module c736000024(input clk, input [3:0] a, b, c, output [11:0] o);
 task automatic tk3(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; if ((x == 13)) begin z = {4{(z == 4)}}; end else begin if (y[0]) begin begin : blk4 z[1] = x[2]; y = z; if ((x < y)) begin z = ((z[1] ? y : x) - z); disable blk4; end end if ((x == 14)) begin if (z[0]) begin z = 4'd15; return; end end end else begin if ((^x)) begin z = x; return; end end end endtask logic [3:0] q1, t2; always_ff @(posedge clk) begin tk3(c, q1, t2); end
 function automatic [3:0] f5(input [3:0] x, input [3:0] y); logic [3:0] t; t = y; f5 = (y + (4'd15 & y)); if ((x < f5)) return ({4{(y == 10)}} ^ {4{(^x)}}); endfunction
 logic [3:0] q6; assign q6 = f5(t2, 4'd0);
 assign o = {q1, t2, q6};
endmodule

//C clk=2
module c736000025(input clk, input [3:0] a, b, c, output [15:0] o);
 task automatic tk3(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; if ((x < y)) begin y[1] = (y == 1); end else begin if ((y < z)) begin y = 4'd0; return; end z = x; end y = ({4{!x[2]}} ^ 4'd0); z[3] = (^x); if (!z[2]) begin y = (!z[0] ? (x & y) : x); return; end endtask logic [3:0] q1, t2; always_ff @(posedge clk) begin tk3(4'd0, q1, t2); end
 task automatic tk6(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; z[2] = x[1]; z = 4'd0; endtask logic [3:0] q4, t5; always_ff @(posedge clk) begin tk6(c, q4, t5); end
 assign o = {q1, t2, q4, t5};
endmodule

//C clk=2
module c736000026(input clk, input [3:0] a, b, c, output [19:0] o);
 logic [3:0] q1, t2; always_ff @(posedge clk) begin if (!b[3]) begin begin : blk3 if ((^c)) begin q1 <= 4'd15; disable blk3; end end end else begin if ((b == 4)) begin q1[0] <= (^t2); end end end
 function automatic [3:0] f4(input [3:0] x, input [3:0] y); logic [3:0] t; t = (y[3] ? (x & y) : x); f4 = (((^x) ? x : y) & (!x[3] ? y : 4'd0)); t = (4'd0 + (f4 ^ x)); if ((^x)) return 4'd0; f4[3] = (y == 3); t = t; endfunction
 logic [3:0] q5; always_ff @(posedge clk) q5 <= f4(4'd15, (q1 ^ b));
 logic [3:0] q6, t7; always_comb begin q6 = ((t2 == 9) ? (a ^ t2) : (q5 + 4'd12)); t7 = c; t7[3] = (^t7); q6[3] = (a < a); for (int i8 = 0; i8 < 4; i8++) begin if ((q5 < t2)) begin begin : blk9 q6 = {4{q6[2]}}; if ((q1 < q5)) begin t7 = b; break; end end t7 = ((c[3] ? b : a) ^ (c & c)); if (q6[2]) begin t7 = q1; continue; end end else begin t7 = 4'd0; if (!q1[1]) break; end if ((^t7)) begin if (t2[2]) begin q6[i8 % 4] = (^q5); q6 = ((t7 - a) + q1); end if ((q5 == 4)) break; if ((a < b)) begin q6 = ((4'd15 ^ a) + (t7 + 4'd15)); end else begin if ((q6 == 1)) begin q6[i8 % 4] = !q6[1]; end else begin q6[i8 % 4] = c[0]; q6 = q6; t7 = c; end if ((q6 == 4)) begin q6 = a; t7 = (c[2] ? (t7 | b) : b); q6[0] = (b < b); end t7 = b; end end end end
 assign o = {q1, t2, q5, q6, t7};
endmodule

//C clk=2
module c736000027(input clk, input [1:0] a, b, c, output [3:0] o);
 logic [1:0] q1, t2; always_ff @(posedge clk) begin t2[0] <= b[0]; if (!c[0]) begin if ((^c)) begin if (b[0]) begin if ((t2 < t2)) begin t2 <= a; q1 <= c; end end else begin t2[0] <= t2[0]; q1 <= t2; end end for (int i3 = 0; i3 < 4; i3++) begin if (b[1]) begin q1 <= c; break; end end end t2[0] <= (^c); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000028(input clk, input [1:0] a, b, c, output [3:0] o);
 logic [1:0] q1, t2; always_comb begin q1 = c; t2 = a; for (int i3 = 0; i3 < 3; i3++) begin q1 = (a ^ a); end end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000029(input clk, input [1:0] a, b, c, output [1:0] o);
 function automatic [1:0] f1(input [1:0] x, input [1:0] y); logic [1:0] t; t = x; f1 = x; if (x[1]) begin if ((t < x)) begin t[1] = (^y); if ((t < f1)) return x; t = 2'd0; end else begin if ((x == 1)) begin t[0] = (x == 1); end else begin f1[0] = !t[0]; end f1 = (x[0] ? f1 : (y & f1)); end if (!f1[1]) begin f1 = 2'd3; f1[0] = (x < x); begin : blk2 if (!x[0]) begin f1 = (t ^ f1); return 2'd3; end if (t[1]) return 2'd3; if (x[0]) begin t[1] = (t == 1); end end end else begin t = y; f1[1] = x[1]; if ((^f1)) begin f1 = ((^t) ? (2'd0 | t) : (f1 - t)); return x; end end end if ((y == 3)) begin t[1] = (y == 2); f1 = f1; end else begin if ((t == 0)) begin if ((^f1)) begin t = y; return x; end if (!x[0]) begin if ((y == 1)) return 2'd3; end else begin if (f1[0]) begin t[0] = !x[0]; f1[0] = x[1]; t = ((y < f1) ? (f1[1] ? t : t) : 2'd3); end t[1] = (f1 < y); if ((f1 == 2)) begin t[0] = x[1]; end end end if ((y == 0)) begin t[1] = t[1]; end end if ((x < t)) return 2'd3; if (!f1[1]) begin f1 = ((x | t) & f1); if ((t < f1)) begin f1 = t; return 2'd3; end begin : blk3 if (!f1[1]) begin f1 = t; return 2'd3; end t = y; if ((^f1)) begin t = y; if ((x == 1)) begin t = {2{(^x)}}; f1[0] = x[1]; end else begin f1 = {2{x[1]}}; t = t; end end end end else begin f1[1] = t[1]; if ((f1 < t)) begin begin : blk4 t = (x - ((x < t) ? t : f1)); f1 = 2'd3; end if ((^y)) begin if (!t[0]) begin f1 = f1; f1[1] = (^f1); end else begin f1 = t; end if (x[1]) return t; end end end endfunction
 logic [1:0] q5; always_ff @(posedge clk) q5 <= f1(q5, (!b[1] ? c : c));
 assign o = {q5};
endmodule

//C clk=2
module c736000031(input clk, input [3:0] a, b, c, output [3:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = y; f1 = (y[0] ? 4'd15 : x); f1[3] = x[3]; for (int i2 = 0; i2 < 2; i2++) begin for (int i3 = 0; i3 < 2; i3++) begin begin : blk4 if ((^t)) continue; end if (x[1]) begin if (!y[1]) begin t = {4{(^y)}}; f1[i3 % 4] = (f1 == 3); end else begin t[i3 % 4] = (t == 8); f1 = {4{f1[3]}}; f1[i3 % 4] = !y[1]; end end begin : blk5 if (y[0]) break; if ((^t)) begin f1 = (!f1[2] ? ((x < f1) ? y : y) : y); disable blk5; end end end end if ((^y)) begin for (int i6 = 0; i6 < 4; i6++) begin if (t[1]) begin if ((t == 0)) begin t = t; break; end end end end t = ((f1 ^ y) | (4'd2 | f1)); endfunction
 logic [3:0] q7; assign q7 = f1(((b - b) - c), ((4'd0 - c) + b));
 assign o = {q7};
endmodule

//C clk=2
module c736000032(input clk, input [7:0] a, b, c, output [23:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = x; f1 = 8'd157; if (f1[7]) begin f1 = ((f1 ^ f1) ^ (x + x)); return x; end if (x[2]) begin t[3] = t[5]; if ((t < y)) begin t = {8{!y[4]}}; return y; end end else begin begin : blk2 t[4] = (^f1); if ((^x)) begin t[2] = t[6]; if ((f1 == 110)) begin t = ((t ^ y) | {8{!x[5]}}); t[7] = (x < y); t[7] = (x == 146); end end else begin  end if (f1[5]) begin t = 8'd255; return y; end end if (y[4]) begin t = {8{(^x)}}; return x; end if ((x < y)) begin if (x[6]) return t; if ((^f1)) begin t = 8'd0; return t; end end end f1 = (8'd255 - ((^y) ? 8'd255 : x)); t[2] = (^f1); endfunction
 logic [7:0] q3; always_ff @(posedge clk) q3 <= f1(c, 8'd0);
 function automatic [7:0] f4(input [7:0] x, input [7:0] y); logic [7:0] t; t = (y ^ (8'd210 | y)); f4 = 8'd62; f4 = ((t - t) ^ 8'd255); if ((f4 == 132)) return t; if (x[6]) return ((x < y) ? (y - y) : (y & y)); if ((y < t)) return t; endfunction
 logic [7:0] q5; always_ff @(posedge clk) q5 <= f4(((q3[6] ? 8'd157 : b) & {8{(a == 232)}}), {8{(^c)}});
 function automatic [7:0] f6(input [7:0] x, input [7:0] y); logic [7:0] t; t = (y & y); f6 = x; if ((x < x)) begin if (t[6]) begin t = (x & (t - x)); return (8'd160 | (y[2] ? y : x)); end end else begin begin : blk7 if ((y == 172)) begin f6[4] = t[0]; if (t[0]) begin t = {8{(^x)}}; end end begin : blk8 if (f6[3]) begin t = (x | (!x[0] ? 8'd0 : y)); disable blk8; end if ((y == 132)) return x; f6[6] = !x[0]; end end end t = x; begin : blk9 t[1] = (t < f6); t = t; f6 = ((t == 93) ? y : y); end begin : blk10 if (!f6[6]) begin t = t; return t; end end endfunction
 logic [7:0] q11; always_ff @(posedge clk) q11 <= f6(q5, b);
 assign o = {q3, q5, q11};
endmodule

//C clk=2
module c736000033(input clk, input [7:0] a, b, c, output [47:0] o);
 logic [7:0] q1, t2; always_comb begin q1 = ((a & b) - (b + c)); t2 = (a & ((c < b) ? 8'd202 : c)); q1[3] = a[2]; begin : blk3 if ((^c)) begin t2 = (t2 + (a ^ a)); disable blk3; end q1 = ((b < a) ? c : (a ^ t2)); end end
 logic [7:0] q4, t5; always_comb begin q4 = {8{c[7]}}; t5 = 8'd236; for (int i6 = 0; i6 < 3; i6++) begin if (q4[1]) begin q4[i6 % 8] = q4[3]; end else begin t5[0] = q1[0]; if (c[1]) begin t5 = t2; break; end end end q4 = t2; t5[6] = (q4 < a); q4 = {8{t5[4]}}; end
 task automatic tk9(input [7:0] x, output [7:0] y, inout [7:0] z); y = x; if ((z < x)) begin if (x[2]) return; if (x[6]) begin if ((x == 113)) begin y = x; return; end if ((z == 60)) return; end else begin if ((y == 230)) begin z[2] = (^y); y = y; end begin : blk10 z[0] = (z == 18); y = {8{x[6]}}; end end if ((^y)) begin z = (z + y); return; end end for (int i11 = 0; i11 < 4; i11++) begin for (int i12 = 0; i12 < 2; i12++) begin y = 8'd0; if (z[0]) begin y = z; continue; end if (!z[3]) continue; end if (!y[4]) begin z = {8{y[7]}}; return; end if (!x[2]) begin begin : blk13  end if (x[2]) begin y = ((x == 106) ? ((^x) ? y : x) : {8{(z == 210)}}); end else begin  end end end for (int i14 = 0; i14 < 2; i14++) begin y = y; end if ((^z)) begin z = x; begin : blk15 z[5] = !x[1]; end if ((z == 74)) return; end else begin begin : blk16 begin : blk17 y[2] = (^y); end end end endtask logic [7:0] q7, t8; always_ff @(posedge clk) begin tk9(q1, q7, t8); end
 assign o = {q1, t2, q4, t5, q7, t8};
endmodule

//C clk=2
module c736000034(input clk, input [1:0] a, b, c, output [3:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; z[1] = (x == 1); y[1] = (^z); begin : blk4 z = {2{(z < y)}}; end if ((y == 2)) return; endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3((b | ((^b) ? a : b)), q1, t2); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000035(input clk, input [1:0] a, b, c, output [3:0] o);
 logic [1:0] q1, t2; always_ff @(posedge clk) begin t2 <= {2{!c[0]}}; end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000036(input clk, input [1:0] a, b, c, output [5:0] o);
 function automatic [1:0] f1(input [1:0] x, input [1:0] y); logic [1:0] t; t = y; f1 = (y - x); if ((x == 0)) begin if (!f1[0]) begin t[1] = (x == 2); if ((x == 0)) return t; if (!t[0]) begin if (x[1]) begin f1[0] = !t[0]; t[1] = y[0]; t = {2{(f1 < y)}}; end end else begin t = t; end end end else begin for (int i2 = 0; i2 < 4; i2++) begin t = y; if (!t[1]) begin f1 = 2'd0; continue; end begin : blk3 if (x[0]) begin t[i2 % 2] = x[1]; t = ((^y) ? (t ^ f1) : x); end end end f1 = ((^t) ? 2'd3 : 2'd3); end for (int i4 = 0; i4 < 3; i4++) begin begin : blk5 f1[i4 % 2] = (f1 < y); t = f1; f1 = x; end end if ((y == 0)) begin t = 2'd0; return t; end f1 = (y[1] ? (x | t) : f1); endfunction
 logic [1:0] q6; always_ff @(posedge clk) q6 <= f1((b & q6), ({2{(b < a)}} - {2{a[1]}}));
 function automatic [1:0] f7(input [1:0] x, input [1:0] y); logic [1:0] t; t = y; f7 = 2'd0; t = 2'd0; if ((^y)) begin f7 = (f7[0] ? t : {2{y[0]}}); return t; end endfunction
 logic [1:0] q8; assign q8 = f7(((c - q6) | (2'd0 | b)), a);
 function automatic [1:0] f9(input [1:0] x, input [1:0] y); logic [1:0] t; t = {2{(x == 2)}}; f9 = {2{x[0]}}; for (int i10 = 0; i10 < 2; i10++) begin if (!t[0]) begin begin : blk11 if (x[1]) begin f9 = (t[0] ? ((f9 == 3) ? x : 2'd3) : {2{t[1]}}); return x; end end begin : blk12 f9 = f9; if ((y < y)) begin t[i10 % 2] = f9[0]; end end f9 = ((t & 2'd1) | 2'd2); end if ((y < t)) break; t[i10 % 2] = f9[1]; end endfunction
 logic [1:0] q13; assign q13 = f9((a ^ b), (2'd1 ^ (q8 & q8)));
 assign o = {q6, q8, q13};
endmodule

//C clk=2
module c736000037(input clk, input [1:0] a, b, c, output [3:0] o);
 logic [1:0] q1, t2; always_comb begin q1 = ((c == 2) ? 2'd3 : (a - b)); t2 = c; if (a[1]) begin if (c[0]) begin if (!a[0]) begin q1[1] = (b == 0); end else begin t2[1] = q1[0]; end end end end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000038(input clk, input [3:0] a, b, c, output [7:0] o);
 task automatic tk3(input [3:0] x, output [3:0] y, inout [3:0] z); y = x; if ((^x)) return; y[3] = (^x); endtask logic [3:0] q1, t2; always_ff @(posedge clk) begin tk3(4'd7, q1, t2); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000039(input clk, input [1:0] a, b, c, output [3:0] o);
 function automatic [1:0] f1(input [1:0] x, input [1:0] y); logic [1:0] t; t = y; f1 = x; f1 = t; t[1] = !t[0]; if (t[1]) begin t = ((x & x) | (x | y)); return t; end begin : blk2 for (int i3 = 0; i3 < 2; i3++) begin if ((t == 2)) begin f1 = ((t < y) ? (f1 - t) : (t - 2'd0)); disable blk2; end f1 = ((f1 - y) + {2{x[0]}}); end begin : blk4 if (f1[0]) begin f1 = x; return x; end if (t[1]) begin if (t[1]) return t; end else begin if (x[0]) disable blk2; if (f1[1]) begin f1 = ((^x) ? f1 : t); end end if (!f1[1]) return (y + y); end if ((t < t)) begin if (!f1[0]) begin f1[1] = (y < x); end t = 2'd0; end else begin f1 = (y ^ (y[0] ? x : t)); end end endfunction
 logic [1:0] q5; assign q5 = f1((b - a), ((c & c) | (a - c)));
 function automatic [1:0] f6(input [1:0] x, input [1:0] y); logic [1:0] t; t = y; f6 = ((y + y) ^ (x | y)); if ((^y)) begin t[1] = (^t); if ((f6 < y)) return x; end else begin if (t[1]) begin if ((x < f6)) begin f6[1] = (f6 < y); end else begin if ((y < y)) begin f6[0] = (y < y); t[1] = !y[1]; f6[1] = !f6[0]; end if ((f6 < f6)) begin t[0] = t[0]; t = (!y[1] ? x : f6); end end end t[1] = (^x); f6 = 2'd1; end endfunction
 logic [1:0] q7; always_ff @(posedge clk) q7 <= f6({2{q5[1]}}, ({2{(a == 1)}} + c));
 assign o = {q5, q7};
endmodule

//C clk=2
module c736000040(input clk, input [7:0] a, b, c, output [15:0] o);
 logic [7:0] q1, t2; always_ff @(posedge clk) begin q1 <= ((a == 146) ? q1 : 8'd244); q1 <= {8{(q1 == 139)}}; end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000041(input clk, input [1:0] a, b, c, output [3:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; y[0] = !z[1]; z = z; endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3(a, q1, t2); end
 assign o = {q1, t2};
endmodule

//C clk=2
module c736000042(input clk, input [1:0] a, b, c, output [11:0] o);
 task automatic tk3(input [1:0] x, output [1:0] y, inout [1:0] z); y = x; if (!x[1]) begin if ((^x)) begin begin : blk4 y = ((y < z) ? (z[1] ? z : z) : y); end begin : blk5 y[0] = x[0]; if ((x < y)) begin z = (z & y); return; end end if (z[1]) begin y = z; return; end end end else begin if ((z < y)) begin y = 2'd0; return; end if (!z[1]) begin z = y; return; end for (int i6 = 0; i6 < 4; i6++) begin begin : blk7 y[i6 % 2] = y[1]; y = ((x - x) | (y - x)); end if ((z == 3)) begin if ((y < z)) begin y = z; z = z; end y[i6 % 2] = y[0]; end if (!y[1]) begin z[i6 % 2] = (^x); end end end if ((^x)) begin for (int i8 = 0; i8 < 3; i8++) begin if ((x < y)) break; end begin : blk9 begin : blk10 if (z[0]) begin z[0] = (z < z); end else begin z[1] = y[1]; z[1] = !x[1]; end z[0] = (^z); end y[0] = (x == 1); end end endtask logic [1:0] q1, t2; always_ff @(posedge clk) begin tk3((2'd3 + (b | c)), q1, t2); end
 logic [1:0] q11, t12; always_comb begin q11 = (t2[1] ? (q1 + q1) : (q1 | t2)); t12 = 2'd1; t12[0] = (^q1); for (int i13 = 0; i13 < 3; i13++) begin if (!q1[0]) begin if (!a[0]) continue; if ((t2 < b)) begin  end else begin t12 = 2'd3; if (!b[1]) begin q11 = q1; q11 = ({2{(^b)}} ^ (2'd0 - b)); end else begin t12[i13 % 2] = (t2 < q1); t12[i13 % 2] = (^t12); t12 = t12; end if (t12[1]) begin q11 = t2; q11[0] = !a[1]; t12 = t2; end else begin q11[i13 % 2] = !a[0]; q11 = 2'd3; end end end end end
 logic [1:0] q14, t15; always_ff @(posedge clk) begin if (t15[1]) begin for (int i16 = 0; i16 < 2; i16++) begin if (q1[1]) begin if ((c == 3)) begin t15 <= (!c[0] ? 2'd0 : ((q14 < t12) ? q11 : t12)); break; end end else begin t15 <= q1; end if (!q11[1]) begin q14 <= (!q11[1] ? t15 : 2'd0); break; end end if ((q1 == 3)) begin begin : blk17  end begin : blk18 if (t15[0]) begin t15 <= 2'd0; disable blk18; end end t15[1] <= !q1[1]; end if ((^a)) begin begin : blk19 t15 <= a; end q14[0] <= (q14 == 2); if ((q11 < q14)) begin q14 <= (!b[1] ? q11 : ((^q11) ? q1 : t15)); end else begin if ((b < t2)) begin q14 <= 2'd3; q14 <= t12; end end end else begin begin : blk20 if (!c[0]) begin q14 <= q1; disable blk20; end if (q11[0]) begin q14[0] <= (q1 == 1); q14 <= (q14 | a); end else begin q14 <= 2'd0; end if ((^a)) begin q14[0] <= (q14 < q14); q14 <= ({2{q11[0]}} | (!q1[0] ? q1 : t2)); q14[1] <= (q14 == 1); end end end end else begin for (int i21 = 0; i21 < 2; i21++) begin if (!b[1]) begin t15 <= 2'd3; end begin : blk22 q14[i21 % 2] <= t12[1]; if (q14[0]) begin t15[i21 % 2] <= (q14 == 1); q14 <= {2{(^t2)}}; t15 <= q1; end else begin q14 <= 2'd3; q14 <= 2'd3; end if (t15[1]) begin q14 <= ((b & 2'd3) + a); continue; end end end end if ((^b)) begin q14[1] <= (q11 < t15); for (int i23 = 0; i23 < 3; i23++) begin if ((b < a)) break; if (t15[1]) begin q14 <= ((t15 - 2'd2) & t12); break; end end end else begin t15 <= 2'd0; q14[1] <= !t12[1]; end end
 assign o = {q1, t2, q11, t12, q14, t15};
endmodule

//C clk=2
module c736000043(input clk, input [1:0] a, b, c, output [9:0] o);
 function automatic [1:0] f1(input [1:0] x, input [1:0] y); logic [1:0] t; t = (2'd3 | y); f1 = x; t[1] = !t[1]; if (t[0]) return (y[0] ? x : (2'd0 ^ x)); endfunction
 logic [1:0] q2; assign q2 = f1(b, ((c == 3) ? (2'd3 + c) : 2'd0));
 logic [1:0] q3, t4; always_comb begin q3 = ((2'd3 ^ 2'd3) + c); t4 = 2'd1; for (int i5 = 0; i5 < 4; i5++) begin if ((b < t4)) begin if ((^a)) begin t4[i5 % 2] = q2[1]; if ((q2 == 3)) begin q3 = 2'd0; t4 = q2; q3 = (c - a); end end if ((^t4)) begin if ((q3 == 3)) break; q3[i5 % 2] = a[1]; q3[i5 % 2] = (a == 2); end end end end
 logic [1:0] q6, t7; always_ff @(posedge clk) begin for (int i8 = 0; i8 < 2; i8++) begin if (q6[1]) continue; end if (t7[0]) begin for (int i9 = 0; i9 < 4; i9++) begin if ((^q6)) begin t7 <= (t7 - 2'd3); break; end q6 <= q3; end end t7 <= c; end
 assign o = {q2, q3, t4, q6, t7};
endmodule

//C clk=2
module c736000044(input clk, input [7:0] a, b, c, output [23:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = y; f1 = (y - (!y[1] ? x : y)); if (y[2]) begin if ((y < f1)) begin if (f1[0]) begin if ((^y)) begin f1 = f1; return y; end if ((x == 69)) begin t[6] = (^y); f1[7] = (x < t); end end else begin if (y[3]) return y; if ((^x)) begin f1 = ((!x[1] ? t : 8'd207) ^ (f1 & x)); return t; end if ((x == 229)) begin t[1] = (^t); f1 = ({8{x[5]}} ^ {8{x[0]}}); f1[3] = f1[3]; end end end t[0] = y[3]; if (y[6]) begin begin : blk2  end t[7] = (^t); begin : blk3 if ((f1 == 40)) begin f1 = 8'd142; return y; end if (t[6]) begin f1 = 8'd0; return x; end end end else begin if ((y < f1)) begin t = y; f1 = {8{(^t)}}; end else begin f1[1] = t[4]; if ((^y)) return t; end if ((t < f1)) begin f1 = ((^x) ? x : 8'd0); return y; end if (t[7]) return x; end end for (int i4 = 0; i4 < 2; i4++) begin t[7] = y[5]; if (t[7]) return y; end f1 = (x | 8'd0); endfunction
 logic [7:0] q5; always_ff @(posedge clk) q5 <= f1(8'd0, 8'd255);
 logic [7:0] q6, t7; always_ff @(posedge clk) begin q6[0] <= q6[0]; q6 <= {8{!q5[1]}}; t7 <= b; end
 assign o = {q5, q6, t7};
endmodule

//C clk=2
module c736000045(input clk, input [3:0] a, b, c, output [23:0] o);
 logic [3:0] q1, t2; always_comb begin q1 = {4{c[1]}}; t2 = c; for (int i3 = 0; i3 < 2; i3++) begin if ((^t2)) begin if (q1[3]) begin t2 = ((b == 13) ? b : 4'd14); continue; end end q1 = ((^c) ? {4{(b == 14)}} : (c[2] ? a : 4'd15)); end if ((q1 == 7)) begin t2 = (4'd15 ^ (t2 | a)); end else begin for (int i4 = 0; i4 < 3; i4++) begin if ((^t2)) begin q1 = 4'd0; if (b[2]) begin q1 = q1; continue; end if ((a < a)) continue; end end begin : blk5 if ((c < t2)) begin q1 = t2; if (!b[1]) begin t2[2] = b[1]; q1[2] = (^c); end end if ((^q1)) disable blk5; if (q1[0]) begin t2 = (c - 4'd10); disable blk5; end end end for (int i6 = 0; i6 < 2; i6++) begin if (t2[0]) begin t2 = 4'd0; break; end q1 = 4'd15; end end
 logic [3:0] q7, t8; always_comb begin q7 = ((q1 | 4'd9) & (q1 ^ a)); t8 = 4'd15; for (int i9 = 0; i9 < 4; i9++) begin if (!b[0]) begin t8 = {4{(b == 8)}}; continue; end end end
 logic [3:0] q10, t11; always_ff @(posedge clk) begin if ((c == 4)) begin q10[2] <= (^a); end t11[2] <= (^q10); if (t11[1]) begin for (int i12 = 0; i12 < 3; i12++) begin q10 <= (c[3] ? q10 : 4'd15); begin : blk13 q10 <= (a[2] ? q10 : 4'd0); end begin : blk14 q10 <= ((t8 < t11) ? (t11 & q1) : a); end end for (int i15 = 0; i15 < 3; i15++) begin if ((^c)) begin t11 <= ({4{(^c)}} & q10); q10[i15 % 4] <= t2[3]; t11 <= a; end if ((^c)) begin if ((t11 < t11)) break; if ((a < b)) begin q10 <= t8; t11 <= c; end q10 <= t2; end t11 <= b; end t11 <= (q1 + t11); end else begin for (int i16 = 0; i16 < 4; i16++) begin begin : blk17 if (q7[3]) begin t11[i16 % 4] <= q7[3]; q10 <= ((!b[3] ? t2 : c) - q7); end if ((t2 == 9)) break; end end end end
 assign o = {q1, t2, q7, t8, q10, t11};
endmodule

//C clk=2
module c736000046(input clk, input [3:0] a, b, c, output [15:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = 4'd15; f1 = ({4{(y == 15)}} | 4'd15); if (f1[2]) begin f1 = 4'd15; return t; end endfunction
 logic [3:0] q2; assign q2 = f1(4'd0, ((b & 4'd0) & (a | a)));
 function automatic [3:0] f3(input [3:0] x, input [3:0] y); logic [3:0] t; t = (4'd0 | y); f3 = x; f3 = 4'd15; begin : blk4 f3 = (f3 - y); begin : blk5 begin : blk6  end end end if ((f3 < x)) begin begin : blk7 if ((f3 == 10)) begin if ((y == 14)) return t; t = ((t & x) ^ 4'd15); end else begin if ((f3 == 6)) disable blk7; end if (!x[3]) begin f3 = ({4{(x < y)}} + (x + 4'd15)); end if ((f3 == 6)) begin f3 = (t[0] ? ((^y) ? x : x) : 4'd12); disable blk7; end end end else begin if (y[3]) begin if (!y[1]) return x; end else begin f3[2] = f3[1]; if ((f3 == 2)) return x; if (!y[3]) return x; end if ((f3 < y)) return x; end endfunction
 logic [3:0] q8; assign q8 = f3(c, a);
 logic [3:0] q9, t10; always_ff @(posedge clk) begin for (int i11 = 0; i11 < 4; i11++) begin for (int i12 = 0; i12 < 3; i12++) begin if ((^q9)) begin  end else begin q9[2] <= b[3]; end if ((q8 < c)) break; if ((q8 == 12)) begin t10[2] <= q8[3]; if (!q2[0]) begin t10 <= q2; continue; end if ((^q9)) begin t10 <= {4{(q2 < q8)}}; t10[i12 % 4] <= (a == 0); end end end end q9 <= ({4{(^a)}} & (q8 ^ a)); end
 assign o = {q2, q8, q9, t10};
endmodule

//C clk=2
module c736000047(input clk, input [7:0] a, b, c, output [23:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = (x - (x | 8'd0)); f1 = ((y - x) & {8{!x[5]}}); f1[4] = y[1]; f1[5] = x[2]; endfunction
 logic [7:0] q2; always_ff @(posedge clk) q2 <= f1(b, {8{!b[3]}});
 task automatic tk5(input [7:0] x, output [7:0] y, inout [7:0] z); y = x; for (int i6 = 0; i6 < 3; i6++) begin if ((y == 45)) begin z = 8'd0; continue; end if ((z == 135)) begin z[3] = y[0]; end y[i6 % 8] = (^z); end z[2] = !y[6]; for (int i7 = 0; i7 < 2; i7++) begin z[i7 % 8] = (y < x); if ((^z)) continue; if (x[4]) begin if ((y == 194)) begin y = z; end else begin if (z[5]) begin y = (z[0] ? (z ^ z) : (8'd0 + 8'd134)); end end if ((^x)) begin if ((y == 135)) begin z[i7 % 8] = x[1]; y[i7 % 8] = (^x); end else begin z = (z ^ (x - x)); end if ((z < y)) begin y = {8{x[4]}}; y = (8'd0 | (y[2] ? 8'd255 : 8'd255)); end else begin y = 8'd0; end end else begin if (y[7]) begin y = (z | x); y[i7 % 8] = (x == 130); y[i7 % 8] = (z == 226); end end begin : blk8 y = (x + y); end end else begin z = {8{!x[1]}}; if (!y[5]) break; y[i7 % 8] = x[0]; end end begin : blk9 if (z[0]) begin if ((x < x)) begin z = y; disable blk9; end if (z[1]) begin if (y[6]) disable blk9; end y[5] = z[7]; end if (y[6]) begin if ((y < z)) begin y[0] = (x == 138); if ((^x)) begin y = (!x[7] ? y : (z ^ 8'd0)); z[6] = (x < x); end end else begin if ((^z)) disable blk9; y[4] = (^y); if ((z == 182)) begin y = y; y[0] = !x[6]; z = 8'd255; end end z[2] = (y < z); end end endtask logic [7:0] q3, t4; always_ff @(posedge clk) begin tk5((b + 8'd255), q3, t4); end
 assign o = {q2, q3, t4};
endmodule

//C clk=2
module c736000048(input clk, input [3:0] a, b, c, output [3:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = ((y - y) + (!x[0] ? x : 4'd1)); f1 = ((^y) ? y : (x[0] ? y : x)); if (!x[2]) return (y | (x + y)); for (int i2 = 0; i2 < 4; i2++) begin t = (!f1[2] ? f1 : (y + f1)); end endfunction
 logic [3:0] q3; always_ff @(posedge clk) q3 <= f1(((^a) ? (b ^ c) : (c - a)), c);
 assign o = {q3};
endmodule

//C clk=2
module c736000051(input clk, input [3:0] a, b, c, output [3:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = (!y[0] ? 4'd10 : y); f1 = ((x + y) - x); if (!f1[2]) begin f1 = f1; return x; end endfunction
 logic [3:0] q2; assign q2 = f1(c, (a - (c | c)));
 assign o = {q2};
endmodule

module t(input  clk, input [3:0] a__3_0_, input [3:0] b__3_0_, input [3:0] c__3_0_, input [7:0] a__7_0_, input [7:0] b__7_0_, input [7:0] c__7_0_, input [1:0] a__1_0_, input [1:0] b__1_0_, input [1:0] c__1_0_, output [11:0] o0_o, output [11:0] o1_o, output [7:0] o2_o, output [7:0] o3_o, output [15:0] o4_o, output [11:0] o5_o, output [23:0] o6_o, output [11:0] o7_o, output [3:0] o8_o, output [15:0] o9_o, output [5:0] o10_o, output [11:0] o11_o, output [7:0] o12_o, output [5:0] o13_o, output [3:0] o14_o, output [7:0] o15_o, output [7:0] o16_o, output [19:0] o17_o, output [9:0] o18_o, output [15:0] o19_o, output [7:0] o20_o, output [19:0] o21_o, output [7:0] o22_o, output [11:0] o23_o, output [15:0] o24_o, output [19:0] o25_o, output [3:0] o26_o, output [3:0] o27_o, output [1:0] o28_o, output [3:0] o29_o, output [23:0] o30_o, output [47:0] o31_o, output [3:0] o32_o, output [3:0] o33_o, output [5:0] o34_o, output [3:0] o35_o, output [7:0] o36_o, output [3:0] o37_o, output [15:0] o38_o, output [3:0] o39_o, output [11:0] o40_o, output [9:0] o41_o, output [23:0] o42_o, output [23:0] o43_o, output [15:0] o44_o, output [23:0] o45_o, output [3:0] o46_o, output [3:0] o47_o);
 c736000000 u0(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o0_o));
 c736000001 u1(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o1_o));
 c736000002 u2(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o2_o));
 c736000003 u3(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o3_o));
 c736000004 u4(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o4_o));
 c736000005 u5(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o5_o));
 c736000006 u6(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o6_o));
 c736000007 u7(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o7_o));
 c736000008 u8(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o8_o));
 c736000009 u9(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o9_o));
 c736000011 u10(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o10_o));
 c736000012 u11(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o11_o));
 c736000013 u12(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o12_o));
 c736000014 u13(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o13_o));
 c736000015 u14(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o14_o));
 c736000016 u15(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o15_o));
 c736000017 u16(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o16_o));
 c736000018 u17(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o17_o));
 c736000019 u18(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o18_o));
 c736000020 u19(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o19_o));
 c736000021 u20(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o20_o));
 c736000022 u21(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o21_o));
 c736000023 u22(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o22_o));
 c736000024 u23(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o23_o));
 c736000025 u24(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o24_o));
 c736000026 u25(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o25_o));
 c736000027 u26(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o26_o));
 c736000028 u27(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o27_o));
 c736000029 u28(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o28_o));
 c736000031 u29(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o29_o));
 c736000032 u30(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o30_o));
 c736000033 u31(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o31_o));
 c736000034 u32(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o32_o));
 c736000035 u33(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o33_o));
 c736000036 u34(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o34_o));
 c736000037 u35(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o35_o));
 c736000038 u36(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o36_o));
 c736000039 u37(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o37_o));
 c736000040 u38(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o38_o));
 c736000041 u39(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o39_o));
 c736000042 u40(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o40_o));
 c736000043 u41(.clk(clk), .a(a__1_0_), .b(b__1_0_), .c(c__1_0_), .o(o41_o));
 c736000044 u42(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o42_o));
 c736000045 u43(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o43_o));
 c736000046 u44(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o44_o));
 c736000047 u45(.clk(clk), .a(a__7_0_), .b(b__7_0_), .c(c__7_0_), .o(o45_o));
 c736000048 u46(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o46_o));
 c736000051 u47(.clk(clk), .a(a__3_0_), .b(b__3_0_), .c(c__3_0_), .o(o47_o));
endmodule
