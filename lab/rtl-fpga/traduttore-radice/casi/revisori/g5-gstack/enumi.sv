module q(input clk, input [3:0] d, output [1:0] o, output [1:0] o2, output [3:0] o3);
  typedef enum logic [1:0] {A=2'd1, B=2'd2, C=2'd3} st_t;
  st_t s = C, r; bit [3:0] z = 6;
  always_ff @(posedge clk) begin case (s) A: if (d[0]) s <= B; B: if (d[1]) s <= C; C: if (d[2]) s <= A; default: s <= A; endcase
    if (d[3]) r <= s; if (d[1]) z[2:1] <= d[3:2]; end
  assign o = s; assign o2 = r; assign o3 = z;
endmodule
