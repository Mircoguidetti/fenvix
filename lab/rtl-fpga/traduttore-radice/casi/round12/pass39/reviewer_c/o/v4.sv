module v4(input clk, input [1:0] p, input [2:0] i, input x, output logic [3:0] g); always_ff @(posedge clk) begin g<='0; for (int k=0;k<4;k++) if (i==k) g[(int'(p)+k)%4]<=x; end endmodule
