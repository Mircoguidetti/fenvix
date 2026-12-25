module c610000000(input clk, input signed [4:0] a, input [4:0] b, input [2:0] s, input e, input rst, output [7:0] o_q2, output [5:0] o_q3);
 function automatic [7:0] f1(input [4:0] x, input [7:0] y); begin if (x > y) return y; f1 = $unsigned((x ? y : x[3:3])); end endfunction
 logic signed [7:0] q2 = 0;
 always @(posedge clk) if (rst) q2 <= 0; else begin q2 <= (~(1'b1 ^ 32'hffffffff)); end
 logic [5:0] q3;
 initial q3 <= 2;
 always_ff @(posedge clk or posedge rst) if (rst) q3 <= 3; else begin if (a[0]) begin q3 <= (~(a[2:2] * 32'hffffffff)); end else begin for (int i=0;i<6;i++) q3[i] <= a[i%5] & e; end end
 assign o_q2 = q2;
 assign o_q3 = q3;
endmodule
