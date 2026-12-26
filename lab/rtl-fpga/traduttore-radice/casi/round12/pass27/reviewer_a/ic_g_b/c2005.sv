//C clk=2
module c2005(input clk, input signed [64:0] a0, input [47:0] a1, input signed [63:0] a2, input signed [127:0] a3, input signed [64:0] a4, input [4:0] a5, output logic [1:0] o0, output logic signed [99:0] o1, output logic [6:0] o2, output logic signed [69:0] o3, output logic [95:0] o4, output logic signed [99:0] o5, output logic [14:0] o6);
wire [2:0] w0 = a5 ^ a5;
wire signed [8:0] w1 = a3 * w0;
wire signed [99:0] w2 = a1 >> w1;
always_comb if ($signed((w1 - a0))) o0 = ((a4 && 64'd2) != |(1'b1)); else o0 = ((!a3 ? a2 : w1) << {a0, a4});
always_comb if (w2) o1 = ((a1 | a2) + (0 & a1)); else o1 = (!a0 ? (-8'sd3 * a4) : (3 <<< 32'hffffffff));
always_comb if ($unsigned((a4 & a3))) o2 = 64'((40'd7 ^ w2)); else o2 = -((64'h8000000000000000 <= a0));
always_ff @(posedge clk) o3 <= {a1, a2};
always_ff @(posedge clk) o4 <= ((15'(w0) - (2 ** 3)) ^ (&w0 ? (32'hffffffff <<< w0) : (0 & 1)));
always_comb if (((a4 <<< w1) + (a0 >> 2))) o5 = (|w2 ? $signed(a0) : (a0 + a2)); else o5 = ((a4 >>> w1) << a5);
always_comb case (w1) 3: o6 = $signed((w1 ^ a4)); a2: o6 = (a5 != a1); default: o6 = {1{w1}}; endcase
endmodule
