module rr #(parameter N = 6)(input logic clk, rst, input logic [N-1:0] req, input logic [N-1:0][7:0] prio, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] id, output logic any);
  logic [$clog2(N)-1:0] last; logic [7:0] best; logic [$clog2(N)-1:0] j;
  always_comb begin gnt = '0; id = '0; any = 0; best = '0; j = '0;
    for (int i = 1; i <= N; i++) begin
      j = $clog2(N)'((int'(last) + i) % N);
      if (req[j] && (!any || prio[j] > best)) begin any = 1; id = j; best = prio[j]; end
    end
    if (any) gnt[id] = 1'b1;
  end
  always_ff @(posedge clk) if (rst) last <= 0; else if (any) last <= id;
endmodule
