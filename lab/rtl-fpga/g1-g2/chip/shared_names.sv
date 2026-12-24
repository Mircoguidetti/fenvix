// Names used twice with different meanings, and the kinds of declaration found in round 32: a signal of the top module
// with the name of an instance of another module (`count`), a second name in one `localparam type`, an enum in a
// `localparam type`, an array of enums, a function that returns a package type, a type that hides one of an imported
// package. A bench bind that uses one of them
// must stop the wrapper: before, it found an implicit net and read 0.
package shn_pkg;
  typedef enum logic [1:0] {I0, I1, I2} st_t;
  typedef logic [2:0] word_t;
endpackage
module shn_counter(input logic clk, input logic en, output logic [7:0] y);
  localparam type byte_t = logic [7:0], cnt_t = logic [3:0];
  localparam type run_t = enum logic [2:0] {LIDLE = 3'd5, LRUN = 3'd6};
  cnt_t c;
  run_t s;
  initial begin y = 8'd0; c = '0; s = LIDLE; end
  always @(posedge clk) begin c <= c + 4'd1; s <= LRUN; if (en) y <= y + 8'd1 + {4'd0, c} + {5'd0, s}; end
endmodule
module shn_timer import shn_pkg::*; (input logic clk, input logic en, output logic [7:0] y);
  localparam type byte_t = logic [7:0], word_t = logic [5:0];    // hides the type of the package
  shn_counter count(.clk(clk), .en(en), .y(y));
endmodule
module shn(input logic clk, input logic [7:0] d, output logic [7:0] q);
  typedef enum logic [1:0] {IDLE = 2'd1, RUN = 2'd2} [1:0] pipe_t;
  function automatic shn_pkg::st_t next_st(input logic x); return x ? shn_pkg::I1 : shn_pkg::I2; endfunction
  logic [7:0] count, t;
  shn_timer u_timer(.clk(clk), .en(d[0]), .y(t));
  initial begin q = 8'd0; count = 8'd0; end
  always @(posedge clk) begin count <= count + d; q <= count + t + {6'd0, RUN} + {6'd0, next_st(d[0])}; end
endmodule
