typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_ringp(input clk, input rst, push, pop, input [7:0] d, output logic [7:0] o); logic [7:0] m [5]; logic [2:0] w, r; always_ff @(posedge clk) if (rst) begin w <= 0; r <= 0; end else begin if (push) begin m[w] <= d; w <= w == 4 ? 0 : w + 1; end if (pop) r <= r == 4 ? 0 : r + 1; end assign o = m[r]; endmodule
