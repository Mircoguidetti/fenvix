// a 64x64 crossbar / age matrix: ordinary nested generate
module t3 #(parameter N = 64)(input clk, input rst, input [N-1:0] req, input [N-1:0] gnt, output [N-1:0] win);
  logic [N-1:0][N-1:0] older;
  genvar i, j;
  generate for (i = 0; i < N; i = i + 1) begin : R
    for (j = 0; j < N; j = j + 1) begin : C
      always_ff @(posedge clk)
        if (rst) older[i][j] <= (i < j);
        else if (gnt[i]) older[i][j] <= 1'b0;
        else if (gnt[j]) older[i][j] <= 1'b1;
    end
    assign win[i] = req[i] & ~|(req & ~older[i] & ~(64'd1 << i));
  end endgenerate
endmodule
