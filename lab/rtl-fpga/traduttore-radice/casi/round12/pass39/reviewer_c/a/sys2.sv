// output-stationary with a packed 3-D vector, borders by assign bits of the same packed array
module sys2 #(parameter N=4)(input logic clk, input logic clr, input logic signed [N-1:0][7:0] a, input logic [N-1:0][7:0] b, output logic [N-1:0][N-1:0][19:0] acc, output logic [N-1:0][7:0] tail);
  logic [N-1:0][N:0][7:0] hx;
  logic [N:0][N-1:0][7:0] vx;
  for (genvar r=0;r<N;r++) begin : gr
    assign hx[r][0] = a[r];
    assign vx[0][r] = b[r];
    assign tail[r] = hx[r][N] ^ vx[N][r];
    for (genvar c=0;c<N;c++) begin : gc
      always_ff @(posedge clk) begin
        hx[r][c+1] <= hx[r][c];
        vx[r+1][c] <= vx[r][c];
        acc[r][c] <= clr ? 20'(signed'(hx[r][c]) * signed'({1'b0,vx[r][c]})) : acc[r][c] + 20'(signed'(hx[r][c]) * signed'({1'b0,vx[r][c]}));
      end
    end
  end
endmodule
