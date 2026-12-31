// weights loaded one half at a time by a counter of rows and columns that never goes out: 5 rows, 4 columns, 12 bits
module f1g(input logic clk, rst_n, v, input logic [5:0] d, output logic [4:0][3:0][11:0] w, output logic done);
  logic [2:0] r; logic [1:0] c; logic h;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin r <= '0; c <= '0; h <= 1'b0; done <= 1'b0; end
    else if (v) begin h <= ~h; if (h) begin c <= c + 1'b1; if (&c) begin r <= r == 3'd4 ? 3'd0 : r + 1'b1; done <= r == 3'd4; end end end
  always_ff @(posedge clk) if (v) begin if (h) w[r][c][11:6] <= d; else w[r][c][5:0] <= d; end
endmodule
