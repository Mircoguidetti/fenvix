module t(input clk, input [7:0] d, input e, output logic [7:0] y, output logic [7:0] z); logic [7:0] c; wire en = c[0] ^ e; wire [7:0] n = en ? c + 1 : d; 
 always_ff @(posedge clk iff en) begin c = n; z <= n; end always_ff @(posedge clk) y <= n; endmodule
