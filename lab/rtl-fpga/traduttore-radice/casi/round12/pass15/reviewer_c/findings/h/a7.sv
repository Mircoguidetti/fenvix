module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
module_x: assert property (@(posedge clk) 1); logic [7:0] m [16]; int p; always_ff @(posedge clk) begin if (en) m[p] <= a; p <= p == 15 ? 0 : p + 1; end assign o = m[b[3:0]]; assign o2 = 0;
endmodule
