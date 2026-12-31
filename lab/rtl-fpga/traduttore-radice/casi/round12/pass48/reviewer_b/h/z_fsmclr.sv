module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [7:0] m[16]; logic [4:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else if (!c[4]) c <= c+1; wire w = c[4] ? we : 1'b1; wire [3:0] wa = c[4] ? a : c[3:0]; always_ff @(posedge clk) begin if (w) m[wa] <= c[4] ? d : 8'h0; q <= m[b]; end assign r = 0;
endmodule
