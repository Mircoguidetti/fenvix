module lat5(input clk, input en, input f, input [7:0] a, output logic [7:0] q);
logic l; always_latch if (en & clk) l = f;
always_ff @(negedge l or negedge a[0]) if (!a[0]) q <= 3; else q <= q + a;
endmodule
