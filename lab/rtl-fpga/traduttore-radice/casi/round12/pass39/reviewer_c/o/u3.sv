module u3(input clk, input [1:0] p, input [2:0] i, input x, output logic [3:0] g); logic [7:0] m [4]; always_ff @(posedge clk) begin g<='0; g[32'(p)]<=x; end always_ff @(posedge clk) ; endmodule
