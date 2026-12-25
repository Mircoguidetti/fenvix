module d1(input clk, rst_n, input [7:0] x[4], input [1:0] s, output logic [7:0] y);
 logic [7:0] pipe [3][4];
 always_ff @(posedge clk) begin pipe[0] <= x; for (int i=1;i<3;i++) pipe[i] <= pipe[i-1]; end
 assign y = pipe[2][s];
endmodule
