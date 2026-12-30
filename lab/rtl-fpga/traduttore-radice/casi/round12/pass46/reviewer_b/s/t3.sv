// fused multiply unit booth radix-4 with carry-save tree function, signed / unsigned mode
module t3 #(parameter N=16) (input logic clk, input logic [N-1:0] a, b, input logic sa, sb, output logic [2*N-1:0] p);
 localparam PP = N/2+1; logic [2*N-1:0] pp [PP]; logic signed [N+1:0] ea; logic [N+2:0] eb; assign ea = {{2{sa & a[N-1]}}, a}, eb = {{2{sb & b[N-1]}}, b, 1'b0};
 typedef struct packed {logic [2*N-1:0] s, c;} csa_t; function automatic csa_t csa(input logic [2*N-1:0] x, y, z); csa.s = x ^ y ^ z; csa.c = ((x & y) | (y & z) | (x & z)) << 1; endfunction
 always_comb for (int i = 0; i < PP; i++) begin logic signed [2*N-1:0] t; t = '0; unique case (eb[2*i +: 3]) 3'b000, 3'b111: t = '0; 3'b001, 3'b010: t = ea; 3'b011: t = ea <<< 1; 3'b100: t = -(ea <<< 1); 3'b101, 3'b110: t = -ea; endcase pp[i] = t << (2*i); end
 csa_t acc; always_comb begin acc = '0; foreach (pp[i]) acc = csa(acc.s, acc.c, pp[i]); end always_ff @(posedge clk) p <= acc.s + acc.c;
endmodule
