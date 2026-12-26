// wait states of a peripheral, worked out from its address: a function with `case ... inside`
module slave #(parameter logic [7:0] ADDR = 8'h42) (input [7:0] a, output [7:0] y, output [7:0] live);
  function automatic int waits(input logic [7:0] x);
    case (x) inside
      8'b0100_????: waits = 5;
      8'b1???_????: waits = 2;
      default:      waits = 0;
    endcase
  endfunction
  localparam int N = waits(ADDR);       // right: 5 for 8'h42, 2 for 8'h90
  assign y = a + 8'(N);
  assign live = a + 8'(waits(a));       // the same function on a signal: here it is right
endmodule
module F1(input [7:0] a, output [7:0] y0, y1, l0, l1);
  slave #(8'h42) u0(a, y0, l0);
  slave #(8'h90) u1(a, y1, l1);
endmodule
