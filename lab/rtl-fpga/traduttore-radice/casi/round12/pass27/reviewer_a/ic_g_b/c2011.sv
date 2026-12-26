//C clk=2
module c2011(input clk, input signed [32:0] a0, input signed [99:0] a1, input [99:0] a2, input signed [127:0] a3, input signed [69:0] a4, input signed [2:0] a5, output logic [63:0] o0, output logic [39:0] o1, output logic signed [39:0] o2, output logic signed [47:0] o3, output logic signed [99:0] o4, output logic [69:0] o5, output logic signed [15:0] o6);
wire signed [2:0] w0 = a3 >> a3;
wire signed [7:0] w1 = a5 ^ a0;
wire signed [31:0] w2 = a0 * w0;
always_ff @(posedge clk) o0 <= ((^a2 ? (8'sd5 & w0) : (&w2 ? -1 : w1)) >> 13);
always_comb if (~((a1 == a5))) o1 = (|a5 ? (!a5 ? a5 : 32'hffffffff) : (a4 ** 3)); else o1 = ({w1, a2} ^ (w0 >>> 39));
always_comb case ((a3 | 64'h8000000000000000)) 0: o2 = ({a0, a1} ^ (^w2 ? 33'h1ffffffff : a5)); a3: o2 = (w2 ? a3 : a2); default: o2 = $unsigned((32'hffffffff - w1)); endcase
always_comb case ($signed(a3)) 2: o3 = ({a5, a0} + (w2 + a0)); a4: o3 = (w0 <= -8'sd3); default: o3 = 3'((w0 >> a5)); endcase
always_ff @(posedge clk) o4 <= a1;
assign o5 = (((a2 | a4) - (a2 >>> a5)) & (2 ** $unsigned(w2)));
always_comb if (((a1 ^ w2) + (a2 - a4))) o6 = w1; else o6 = ((a5 * w0) << 46);
endmodule
