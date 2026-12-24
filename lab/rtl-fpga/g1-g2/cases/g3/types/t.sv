package tp; typedef enum logic [1:0] {IDLE, RUN, STOP = 2'd3} st_t; endpackage
// enum, signed, ranges that do not end at 0, 200 bits, one bit, an array of bits in a port with [low:high]
module t import tp::*; (input logic clk, input st_t want, input logic signed [7:0] a, input logic [199:0] big, output st_t next,
    output st_t state, output logic signed [9:2] s, output logic [0:199] mixed, output logic odd, output logic signed [8:0] sum);
  logic signed [7:0] acc = -5; logic [199:0] keep = 200'h123456789abcdef;
  always_comb begin next = state; if (want == STOP || state == IDLE) next = want; else if (acc < 0) next = RUN; end
  assign s = acc >>> 1; assign mixed = {keep[99:0], big[199:100]} ^ big; assign odd = ^big ^ ^keep; assign sum = a + acc;
  always_ff @(posedge clk) begin state <= next; acc <= acc + a; keep <= {keep[198:0], odd}; end
endmodule
