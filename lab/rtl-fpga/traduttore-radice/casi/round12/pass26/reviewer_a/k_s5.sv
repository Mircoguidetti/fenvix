module s5(input clk, tck, rst, input [7:0] a, output logic [7:0] m, o, w, output logic r);
  logic [7:0] mem [4]; logic none = 0;
  always_ff @(posedge tck) if (none) mem[a[1:0]] <= a;
  always_latch if (tck) m = a;
  always_ff @(posedge clk or posedge rst) if (rst) o <= 0; else o <= m; 
  always_ff @(negedge clk) r <= tck; assign w = mem[a[3:2]];
endmodule
