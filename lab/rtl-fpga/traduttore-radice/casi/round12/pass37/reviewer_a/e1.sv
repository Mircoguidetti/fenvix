module e1(input logic clk, input logic w0,w1,w2, input logic [1:0] i,j,k, input logic [7:0] a,b,c, output logic [7:0] o0,o1);
 logic [7:0] t [0:1][0:3];
 always_ff @(posedge clk) begin if (w0) t[0][i] <= a; if (w1) t[1][i] <= b; end
 always_ff @(posedge clk) if (w2) t[0][j] <= c;
 assign o0 = t[0][k]; assign o1 = t[1][k];
endmodule
