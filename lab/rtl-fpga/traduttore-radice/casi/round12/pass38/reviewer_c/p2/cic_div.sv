module cic_div(input logic clk, rst_n, st, input logic signed [31:0] n, d, output logic signed [31:0] q, r, output logic rdy);
  logic [63:0] rq; logic [31:0] dv; logic [5:0] c; logic sn, sd; wire [32:0] t = {1'b0, rq[62:31]} - {1'b0, dv};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; rq <= 0; dv <= 0; sn <= 0; sd <= 0; end else if (st && c==0) begin c <= 32; rq <= {32'h0, n[31] ? -n : n}; dv <= d[31] ? -d : d; sn <= n[31]; sd <= d[31]; end else if (c!=0) begin c <= c-1; rq <= t[32] ? {rq[62:0],1'b0} : {t[31:0], rq[30:0], 1'b1}; end
  assign rdy = c==0; assign q = sn^sd ? -rq[31:0] : rq[31:0]; assign r = sn ? -rq[63:32] : rq[63:32];
endmodule
