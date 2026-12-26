module top(input clk, rst, input [2:0] idx, input set, input [7:0] id, output [12:0] y, e);
  typedef struct packed { logic [7:0] id; logic [4:0] pend; } ent_t;   // 5 requests, an index of 3 bits
  ent_t r;
  always_ff @(posedge clk)
    if (rst) begin r.id <= id; r.pend <= '0; end
    else if (set) r.pend[idx] <= 1'b1;
  logic [7:0] rid; logic [4:0] rp;                                    // the same, in two variables
  always_ff @(posedge clk)
    if (rst) begin rid <= id; rp <= '0; end
    else if (set) rp[idx] <= 1'b1;
  assign y = r; assign e = {rid, rp};
endmodule
