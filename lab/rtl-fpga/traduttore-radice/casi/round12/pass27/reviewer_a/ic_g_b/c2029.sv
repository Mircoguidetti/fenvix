//C clk=2
module c2029(input clk, input signed [69:0] a0, input [4:0] a1, input [2:0] a2, input [63:0] a3, input signed [31:0] a4, input signed [62:0] a5, output logic [6:0] o0, output logic [64:0] o1, output logic signed [32:0] o2, output logic [95:0] o3, output logic signed [2:0] o4, output logic [30:0] o5, output logic signed [2:0] o6);
wire signed [2:0] w0 = a2 >> a4;
wire signed [7:0] w1 = w0 + a3;
wire signed [7:0] w2 = a0 * a5;
always_comb case ((a3 <<< a4)) 64'd2: o0 = (!a5 ? {2{a3}} : (2 ** a3)); a5: o0 = (a4 & a3); default: o0 = ($signed(a0) <<< 40); endcase
always_comb case ((|a2 ? a5 : a0)) 64'h8000000000000000: o1 = (a4 ** $unsigned(a4)); a0: o1 = {a0, a5}; default: o1 = w0; endcase
assign o2 = ((^w0 ? (a1 & 0) : (a0 != w1)) * ((a4 ^ a4) - (a4 + w0)));
always_ff @(posedge clk) o3 <= ((65'(a1) || (1'b1 | a2)) >>> 13);
always_comb case (-(w2)) 33'h1ffffffff: o4 = (1 ** w0); a4: o4 = ~(3); default: o4 = a4; endcase
always_comb if ($signed((a5 ^ a4))) o5 = ((a3 ^ a5) > (a3 | a4)); else o5 = ((w0 - -1) | (w1 < w2));
always_comb if ((2 ** a1)) o6 = {a1, a2}; else o6 = w1;
endmodule
