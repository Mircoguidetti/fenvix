module t(input clk, input [7:0] d, input [2:0] a, b, input we, output logic [7:0] q, r, output logic [7:0] p);
 logic [7:0] m [8]; wire [7:0] byp = (we && a==b) ? d : m[b]; logic [7:0] tmp;
 always @(posedge clk) begin tmp = byp; if (we) m[a] <= d; q <= tmp; tmp = tmp + 1; r <= tmp; end
 assign p = tmp;
endmodule
