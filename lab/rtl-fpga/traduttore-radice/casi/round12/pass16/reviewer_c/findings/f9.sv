module f9(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q; always_latch if (!clk) q[a[2:0]] = en;
 assign o = q;
endmodule
