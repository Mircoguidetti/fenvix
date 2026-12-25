module d3(input clk, input [2:0] i, input [7:0] d, input [3:0] we, output logic [7:0] y, z);
 always_ff @(posedge clk) begin if (we[0]) y[{i[1:0],1'b0}] = d[0]; if (we[1]) z <= y; end
 always_ff @(posedge clk) begin if (we[2]) y[{i[1:0],1'b1}] = d[1]; end
endmodule
