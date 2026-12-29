module w2 #(parameter N=80)(input logic clk, rst_n, input logic [7:0] d, input logic [6:0] b, input logic v, output logic [7:0] q);
  logic [7:0] r [N], n [N]; always_comb begin n = r; if (v) begin for (int i=N-1;i>0;i--) n[i] = r[i-1]; n[0] = d; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= '{default:'0}; else r <= n; assign q = r[b];
endmodule
