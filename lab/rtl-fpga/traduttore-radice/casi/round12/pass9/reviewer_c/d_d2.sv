module d2(input clk, rst_n, input [7:0] x[4], input [1:0] s, output logic [7:0] y);
 logic [7:0] pipe [3][4];
 always_ff @(posedge clk) begin for (int i=0;i<3;i++) for (int j=0;j<4;j++) pipe[i][j] <= i==0 ? x[j] : pipe[i-1][j]; end
 assign y = pipe[2][s];
endmodule
