//C clk=2
module c2038(input clk, input signed [95:0] a0, input [95:0] a1, input signed [39:0] a2, input signed [6:0] a3, input signed [63:0] a4, input signed [63:0] a5, output logic [31:0] o0, output logic signed [0:0] o1, output logic [6:0] o2, output logic [127:0] o3, output logic [2:0] o4, output logic [32:0] o5, output logic [64:0] o6);
wire [8:0] w0 = a5 >> a2;
wire signed [95:0] w1 = a1 ^ a1;
wire signed [64:0] w2 = a1 >> a5;
always_comb if (((33'h1ffffffff & -8'sd3) >>> 34)) o0 = ((w2 + 40'd7) * (w1 & a1)); else o0 = (|a1 ? (32'hffffffff | a1) : (2 ** 3));
always_comb case ((64'h8000000000000000 * a0)) 33'h1ffffffff: o1 = (32'hffffffff ** w0); a5: o1 = (64'h8000000000000000 ** w0); default: o1 = ((w0 * w1) ** 3); endcase
always_ff @(posedge clk) o2 <= a1;
always_comb case ((!a0 ? a1 : w1)) 2: o3 = ({a0, a2} ^ (w2 - a4)); a4: o3 = 9'(w2); default: o3 = ((a3 + 32'hffffffff) & (w0 ^ a5)); endcase
assign o4 = (a4 << (w0 ** 2));
assign o5 = w2;
always_comb if (((a3 ** w0) >= w1[8:7])) o6 = ({w1, w0} - (a5 * 0)); else o6 = (&a2 ? (&a1 ? -1 : w2) : (40'd7 ** 3));
endmodule
