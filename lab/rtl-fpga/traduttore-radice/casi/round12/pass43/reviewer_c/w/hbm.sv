// AXI width converter, reorder by id with linked lists in memories, outstanding table; free list; two processes; packed unions
module olist #(parameter int IDW = 3, D = 16, W = 40) (input logic clk, rst_n, input logic pv, output logic pr, input logic [IDW-1:0] pid, input logic [W-1:0] pd, input logic qv, input logic [IDW-1:0] qid, output logic qr, output logic [W-1:0] qd);
 localparam int DW = $clog2(D); logic [W-1:0] dat [D]; logic [DW-1:0] nxt [D]; logic [DW-1:0] head [2**IDW], tail [2**IDW]; logic [2**IDW-1:0] vld; logic [D-1:0] fr;
 logic [DW-1:0] fi; logic any; always_comb begin fi = '0; any = 1'b0; for (int k = D-1; k >= 0; k--) if (fr[k]) begin fi = DW'(k); any = 1'b1; end end
 assign pr = any; assign qr = vld[qid]; assign qd = dat[head[qid]]; wire push = pv & pr, pop = qv & qr; wire same = push && pop && pid == qid; wire lastp = head[qid] == tail[qid];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin fr <= '1; vld <= '0; end else begin
  if (push) fr[fi] <= 1'b0; if (pop) fr[head[qid]] <= 1'b1;
  if (pop && lastp) vld[qid] <= same; if (push && !(same && 1'b0)) vld[pid] <= 1'b1; end
 always_ff @(posedge clk) begin if (push) begin dat[fi] <= pd; if (vld[pid] && !(same && lastp)) nxt[tail[pid]] <= fi; else head[pid] <= fi; tail[pid] <= fi; end if (pop && !lastp) head[qid] <= nxt[head[qid]]; end
endmodule
module hbm (input logic clk, rst_n, input logic v, output logic r, input logic [2:0] id, input logic [159:0] d, input logic [1:0] sz, input logic qv, input logic [2:0] qid, output logic qr, output logic [39:0] qd, output logic [3:0] beat);
 logic [159:0] h; logic [1:0] c, s; logic f; logic [2:0] hid; logic pr; assign r = ~f | (pr && c == s); always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin f <= 0; c <= 0; s <= 0; hid <= 0; h <= 0; end else if (r) begin f <= v; c <= 0; s <= sz; hid <= id; if (v) h <= d; end else if (pr & f) begin c <= c + 1; h <= h >> 40; end
 olist #(.IDW(3), .D(16), .W(40)) o (.clk, .rst_n, .pv(f), .pr, .pid(hid), .pd(h[39:0]), .qv, .qid, .qr, .qd); assign beat = 4'b1 << c;
endmodule
