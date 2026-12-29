module t(input logic clk, input logic [11:0] d, output logic [11:0] q); localparam N=9; logic [N:0][11:0] p; always_ff @(posedge clk) begin p[0]<=d; p[N:1]<=p[N-1:0]; end assign q=p[N]; endmodule
