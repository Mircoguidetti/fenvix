module n1 #(parameter N=6)(input logic clk, rst_n, input logic [2:0] i, input logic [7:0] d, input logic we, output logic [7:0] q, output logic [7:0] m, output logic hit);
  logic [7:0] a [N]; always_ff @(posedge clk) if (we && i < N) a[i] <= d;
  assign q = (i < N) ? a[i] : 8'h0; assign m = a[i < N ? i : 0]; assign hit = i inside {[0:N-1]} && a[i] == d;
endmodule
