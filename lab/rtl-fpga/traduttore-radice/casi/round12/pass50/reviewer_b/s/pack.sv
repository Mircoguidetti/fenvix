// valid bytes pushed together, then appended to a residue
module pack #(parameter N=SIZE, CW=$clog2(2*N+1))(input logic clk, rst_n, iv, input logic [N-1:0] keep, input logic [N-1:0][7:0] d, output logic ov, output logic [N-1:0][7:0] q, output logic [CW-1:0] left);
  logic [2*N-1:0][7:0] buf_q, buf_d; logic [CW-1:0] c_q, c_d;
  always_comb begin
    buf_d = buf_q; c_d = c_q; ov = 1'b0; q = '0;
    if (iv) for (int i = 0; i < N; i++) if (keep[i]) begin buf_d[c_d[CW-2:0]] = d[i]; c_d = c_d + 1'b1; end
    if (c_d >= CW'(N)) begin ov = 1'b1; q = buf_d[N-1:0]; buf_d = {{N{8'h0}}, buf_d[2*N-1:N]}; c_d = c_d - CW'(N); end
  end
  assign left = c_q;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin buf_q <= '0; c_q <= '0; end else begin buf_q <= buf_d; c_q <= c_d; end
endmodule
