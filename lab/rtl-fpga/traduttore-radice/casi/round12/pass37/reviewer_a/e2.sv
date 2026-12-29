module e2(input logic clk, input logic w0,w1, input logic [1:0] i,j,k, input logic [7:0] a,b, output logic [7:0] o0,o1);
 logic [7:0] t [0:1][0:3];
 always_ff @(posedge clk) if (w0) t[0][i] <= a;
 always_ff @(posedge clk) if (w1) t[1][j] <= b;
 assign o0 = t[0][k]; assign o1 = t[1][k];
endmodule
