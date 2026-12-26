// an address made of a base and a signed offset, put in a request by name: the value for the standard is in `right`
module min_struct(input clk, input [15:0] base, input signed [7:0] off, input we, output logic [15:0] addr, right, output e1);
  typedef struct packed {logic we; logic [15:0] addr;} req_t;
  req_t r;
  assign r = '{we: we, addr: base + 16'(off >>> 2)};
  assign addr = r.addr;
  assign right = base + 16'(off >>> 2);     // the same expression, alone
  assign e1 = addr != right;
endmodule
