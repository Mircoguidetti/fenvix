module a221(input clk, input ck2, input rn, input en, input [7:0] a, b, input [3:0] i, output logic [7:0] q1, q2, q3);
 
 logic [7:0] t; always_ff @(posedge clk) t = a + 8'(1);
 logic [7:0] h [0:3];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0] <= 0; end else begin h[0] <= (t & h[0]); end
 always_ff @(posedge ck2 or negedge rn) if (!rn) begin h[1] <= 2; end else begin h[1] <= (h[0] | ((b | h[0]) - (b + h[1]))); end
 assign h[2] = h[1];
 assign h[3] = (a & a);
 assign q1 = h[i[1:0]];
 always_ff @(posedge ck2) q2 <= h[i[1:0]];
 assign q3 = h[1];
endmodule
