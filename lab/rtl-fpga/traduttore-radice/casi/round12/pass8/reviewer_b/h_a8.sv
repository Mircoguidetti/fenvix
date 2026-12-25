module t(input clk, input [1:0] i, input [7:0] d, input [3:0] we, output logic [35:0] m, output logic [7:0] y); 
 for (genvar b=0;b<3;b++) always_ff @(posedge clk) begin if (we[b]) m[i*9+b*3+:3] <= d[b*2+:3]; end
 assign y = m[{i,3'b0}+:8];
endmodule
