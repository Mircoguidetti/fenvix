// Each output has more than one reader: with one, Verilator joins the logic to the reader and shows its value before time 0
// has settled, also in the chip alone, and the check of the wrapper on a `force` is one more reader (RISULTATI.md, G3).
// counts the changes of each output from time 0, with the input tied, declared and given in an `initial`
module tb; reg clk = 0; reg [3:0] a = 4'd9, b; integer c[0:11]; integer k;
  wire [3:0] y[0:2], n[0:2], w[0:2]; wire one[0:2];
  zi d0(clk, 4'd5, y[0], n[0], one[0], w[0]); zi d1(clk, a, y[1], n[1], one[1], w[1]); zi d2(clk, b, y[2], n[2], one[2], w[2]);
  initial b = 4'd12;
  initial $display("start %h %h %h", y[0], y[1], y[2]);
  for (genvar i = 0; i < 3; i++) begin
    initial begin c[i] = 0; forever begin @(y[i]); c[i] = c[i] + 1; end end
    always @(n[i]) $display("%0t n%0d %h", $time, i, n[i]);
    always @(posedge one[i]) $display("%0t one%0d", $time, i);
    always @(posedge clk) $display("%0t up%0d %h %h %b", $time, i, y[i], n[i], one[i]);
    always @(negedge clk) $display("%0t down%0d %h %h %b", $time, i, y[i], n[i], one[i]);
    always @(w[i]) $display("%0t w%0d %h", $time, i, w[i]);
  end
  initial begin #1 $display("%h %h %h changes %0d %0d %0d", y[0], y[1], y[2], c[0], c[1], c[2]);
    for (k = 0; k < 10; k = k + 1) begin #1 clk = 1; #1 a = a + 1; #1 clk = 0; end
    $display("%h %h %h changes %0d %0d %0d", y[0], y[1], y[2], c[0], c[1], c[2]); $finish; end
endmodule
