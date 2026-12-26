module min_div(input clk, input [15:0] base, input signed [7:0] off, output logic [15:0] addr, right, output e1);
  typedef struct packed {logic we; logic [15:0] addr;} req_t; req_t r;
  always_comb r = '{1'b1, base + 16'(off / 4)};
  assign addr = r.addr; assign right = base + 16'(off / 4); assign e1 = addr != right;
endmodule
