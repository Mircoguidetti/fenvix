// Only Verilator, no code of this project: an input that changes with `=` after a `#0`. y must be ~a and z must be a & b
// at every later instant.
module c (input [3:0] a, input [3:0] b, output [3:0] y, output [3:0] z);
  assign y = ~a;
  assign z = a & b;
endmodule
module tb;
  reg [3:0] a = 0, b = 0;
  wire [3:0] y, z;
  c dut (.*);
  always @(y or z) $display("%0t change y %h z %h", $time, y, z);
  initial begin
    repeat (4) begin
      #2 a = a + 1;
      #0 a = a + 3; b = b + 5;
      #1 $display("%0t a %h b %h y %h z %h%s", $time, a, b, y, z, (y == ~a && z == (a & b)) ? "ok" : "STALE");
    end
    $finish;
  end
endmodule
