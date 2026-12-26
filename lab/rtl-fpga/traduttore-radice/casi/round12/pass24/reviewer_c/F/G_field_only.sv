module top(input clk, rst, input [2:0] idx, input set, input [7:0] id, output [12:0] y);
  typedef struct packed { logic [7:0] id; logic [4:0] pend; } ent_t;   // 5 requests, an index of 3 bits
  ent_t r;
  always_ff @(posedge clk)
    if (rst) begin r.id <= id; r.pend <= '0; end
    else if (set) r.pend[idx] <= 1'b1;
  assign y = r;
endmodule
