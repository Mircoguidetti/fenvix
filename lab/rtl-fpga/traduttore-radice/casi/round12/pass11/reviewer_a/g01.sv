module g01(input clk, input [7:0] in, output logic [7:0] n, output logic [7:0] tag, output logic [7:0] triggers, output logic [7:0] o);
 always @(posedge clk) begin n = in; tag = n + 1; end
 always @(posedge clk) begin triggers <= n ^ tag; o = n; end
endmodule
