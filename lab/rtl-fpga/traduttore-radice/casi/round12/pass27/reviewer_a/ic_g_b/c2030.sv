//C clk=2
module c2030(input clk, input signed [39:0] a0, input [47:0] a1, input signed [8:0] a2, input [4:0] a3, input [127:0] a4, input [32:0] a5, output logic [2:0] o0, output logic [39:0] o1, output logic [4:0] o2, output logic [14:0] o3, output logic signed [62:0] o4, output logic [1:0] o5, output logic [4:0] o6);
wire [32:0] w0 = a5 - a5;
wire [39:0] w1 = a4 * a4;
wire [1:0] w2 = w0 ^ a3;
always_comb case ((64'h8000000000000000 >> w2)) 0: o0 = (63'(1'b1) >> w2); a5: o0 = (w2 + a2); default: o0 = {w1, a5}; endcase
always_comb case ((32'hffffffff & w1)) 40'd7: o1 = (!(w2) ? 33'(-8'sd3) : (a2 != w2)); a0: o1 = a4; default: o1 = ((a1 ^ a4) && (a5 + 2)); endcase
always_comb if ({a2, a4}) o2 = (a1 ^ ^(a0)); else o2 = (|w2 ? a5 : (1'b1 & a5));
always_comb if ({a2, a0}) o3 = |((w0 == 2)); else o3 = (65'(w0) | (a0 << w2));
always_ff @(posedge clk) o4 <= w0;
always_comb if (((33'h1ffffffff - w1) | (40'd7 ** a5))) o5 = ($signed(a2) - (a3 ^ a5)); else o5 = (a3 ^ (-1 | a3));
always_ff @(posedge clk) o6 <= $unsigned((!w1 ? (a3 | a2) : $signed(a4)));
endmodule
