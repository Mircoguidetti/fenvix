module t(input clk, input [15:0] ihl, tl, pl, input v, output logic bad); always_ff @(posedge clk) if (v) bad <= 18'(ihl) + 18'(tl) + 18'(pl) == 18'd1500; endmodule
