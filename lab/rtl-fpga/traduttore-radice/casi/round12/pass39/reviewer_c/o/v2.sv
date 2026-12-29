module v2(input clk, input [1:0] p, input [2:0] i, input x, output logic [3:0] g); always_ff @(posedge clk) begin g<='0; g[(p+i)%4]<=x; end endmodule
