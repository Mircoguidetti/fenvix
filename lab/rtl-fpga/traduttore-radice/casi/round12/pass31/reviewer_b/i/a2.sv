// an "active low" wire, that somebody has given a value to where it is declared
module gen(input clk, input rst, input v, output logic busy_n); always_ff @(posedge clk) if (rst) busy_n <= 1; else if (v) busy_n <= ~busy_n; endmodule
module a2(input clk, input rst, input v, output logic [3:0] n, output rdy); logic busy_n = 1'b1; gen u(.clk, .rst, .v, .busy_n); assign rdy = busy_n; always_ff @(posedge clk) if (rst) n <= 0; else if (!busy_n) n <= n + 1; endmodule
