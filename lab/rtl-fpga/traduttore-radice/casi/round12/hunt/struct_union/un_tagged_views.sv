module un_tagged_views(input clk, input [31:0] d, input [1:0] k, input m, output logic [31:0] o, output [7:0] b);
  typedef union packed { logic [31:0] w; logic [1:0][15:0] h; logic [3:0][7:0] b; } u; u r;
  always_ff @(posedge clk) if (m) r.b[k] <= d[7:0]; else begin r.w <= d; r.h[k[0]] <= r.h[~k[0]]; end
  assign o = r; assign b = r.b[k];
endmodule
