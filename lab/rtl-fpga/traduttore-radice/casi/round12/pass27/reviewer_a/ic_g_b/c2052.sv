//C clk=2
module c2052(input clk, input signed [69:0] a0, input signed [15:0] a1, input [62:0] a2, input [31:0] a3, input signed [2:0] a4, input signed [6:0] a5, output logic signed [16:0] o0, output logic [47:0] o1, output logic signed [30:0] o2, output logic signed [69:0] o3, output logic [16:0] o4, output logic [63:0] o5, output logic [30:0] o6);
wire [39:0] w0 = a2 + a3;
wire [16:0] w1 = w0 ^ a4;
wire [32:0] w2 = a0 - a4;
always_comb case ((w2 >>> a4)) 0: o0 = ((a2 >>> a2) <<< {2{a1}}); a1: o0 = (a2 + 2); default: o0 = ((w1 + a4) && (0 < a0)); endcase
always_comb case ((33'h1ffffffff ^ a1)) 3: o1 = ((a5 & a0) << a5); a5: o1 = (1'b1 ^ a5); default: o1 = ((a1 >> a4) < (a3 <<< a4)); endcase
always_comb case ((0 * a1)) 64'd2: o2 = (|(8'sd5) <<< w2); a1: o2 = 65'(40'd7); default: o2 = ($signed(a0) <<< w1); endcase
assign o3 = (((w1 - 33'h1ffffffff) & (a0 * a4)) < (a4 & 100'(a0)));
always_comb case ((a2 >= 1)) 64'd2: o4 = ((a5 || w1) >> a5); w1: o4 = (a1 ^ a3); default: o4 = (w1 & {w0, a5}); endcase
always_comb if ((a1 << w2)) o5 = (w0 <<< a0); else o5 = ((a0 ? w2 : a4) & $signed(a2));
always_ff @(posedge clk) o6 <= {2{w1}};
endmodule
