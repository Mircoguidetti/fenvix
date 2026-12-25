module aa10(input clk, input [7:0] a, output logic [7:0] y);
 parameter DEBUG = 0; wire on = 1;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a;
 real r; string s; int q[$];
 initial if (DEBUG != 0) begin r = 1.5; s = "x"; q.push_back(3); $monitor("%d", y); end
endmodule
