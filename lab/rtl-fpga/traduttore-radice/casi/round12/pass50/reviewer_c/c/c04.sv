// clock divider by 1/2/4/3 with 50 percent duty, enable synchronised on low phase, per tile clocks, handshake between the divided clocks
module cdiv (input logic clk, rst_n, input logic [1:0] sel, output logic ck); 
  logic [1:0] c3; logic d2, d4, p3, n3, h; 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin d2 <= 0; d4 <= 0; c3 <= 0; p3 <= 0; end else begin d2 <= ~d2; if (d2) d4 <= ~d4; c3 <= c3 == 2 ? 0 : c3 + 1; p3 <= c3 == 2; end
  always_ff @(negedge clk or negedge rst_n) if (!rst_n) n3 <= 0; else n3 <= p3;
  always_comb case (sel) 0: ck = clk; 1: ck = d2; 2: ck = d4; default: ck = p3 | n3; endcase
endmodule
module c04 (input logic clk, rst_n, input logic [1:0] s0, s1, input logic v, input logic [15:0] d, output logic rdy, output logic [15:0] q, output logic [7:0] n);
  logic c0, c1; logic rq, ak; logic [1:0] rs, as; logic [15:0] h;
  cdiv a (.clk, .rst_n, .sel(s0), .ck(c0)); cdiv b (.clk, .rst_n, .sel(s1), .ck(c1));
  always_ff @(posedge c0 or negedge rst_n) if (!rst_n) begin rq <= 0; as <= 0; h <= 0; end else begin as <= {as[0], ak}; if (v && rdy) begin rq <= ~rq; h <= d; end end
  assign rdy = rq == as[1];
  always_ff @(posedge c1 or negedge rst_n) if (!rst_n) begin rs <= 0; ak <= 0; q <= 0; n <= 0; end else begin rs <= {rs[0], rq}; if (rs[1] != ak) begin ak <= rs[1]; q <= q + h; n <= n + 1; end end
endmodule
