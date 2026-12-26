//C clk=2
module c2045(input clk, input [4:0] a0, input [8:0] a1, input [30:0] a2, input signed [14:0] a3, input [6:0] a4, input [99:0] a5, output logic signed [63:0] o0, output logic signed [32:0] o1, output logic [95:0] o2, output logic [4:0] o3, output logic [16:0] o4, output logic [16:0] o5, output logic signed [15:0] o6);
wire signed [4:0] w0 = a1 * a2;
wire [0:0] w1 = a4 * a2;
wire [0:0] w2 = a5 >> a4;
always_ff @(posedge clk) o0 <= (|({a0, w1}) >>> a3);
always_comb case ((a0 | 3)) 32'hffffffff: o1 = w1; a5: o1 = (a5 ^ -1); default: o1 = {w1, w2}; endcase
always_comb case ($countones(a1)) 32'hffffffff: o2 = ((w0 > w1) < (1 | w1)); a0: o2 = (a1 << 25); default: o2 = ($unsigned(8'sd5) || {4{a0}}); endcase
assign o3 = (40'd7 ** 2);
always_ff @(posedge clk) o4 <= {4{a3}};
always_comb if (((a5 ^ 64'h8000000000000000) - 96'(a4))) o5 = -(a2[29:26]); else o5 = a2;
always_comb case ((w0 >>> w1)) 64'h8000000000000000: o6 = a2; w2: o6 = (a0 << 65); default: o6 = (2 ** $unsigned(w0)); endcase
endmodule
