module r2(input bit clk, input byte d [2:1][3], output byte q [2:1][3], output shortint s); always_ff @(posedge clk) begin q <= d; s <= d[2][1]*q[1][2]; end endmodule
