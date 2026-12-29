module widevec #(parameter N=64)(input logic clk, rst_n, input logic [N*16-1:0] a, b, input logic [N-1:0] k, input logic [2:0] op, input logic [5:0] sh, output logic [N*16-1:0] q, output logic [N-1:0] c, output logic [21:0] red);
  logic [N*16-1:0] r; logic [N-1:0] cmp;
  for (genvar i=0;i<N;i++) begin : l wire signed [15:0] x = a[16*i+:16], y = b[i*16+:16]; logic signed [15:0] z; wire signed [31:0] pr = x*y;
    always_comb unique case (op) 3'd0: z = x+y; 3'd1: z = x-y; 3'd2: z = (x>y)?x:y; 3'd3: z = 16'((pr + 32'sd16384) >>> 15); 3'd4: z = x >>> y[3:0]; 3'd5: z = (x[15]) ? -x : x; 3'd6: z = x & y; default: z = a[16*((i+sh)%N)+:16]; endcase
    assign r[16*i+:16] = z; assign cmp[i] = x < y; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; c <= '0; end else begin c <= cmp; for (int i=0;i<N;i++) if (k[i]) q[16*i+:16] <= r[16*i+:16]; end
  always_comb begin red = '0; for (int i=0;i<N;i++) red = red + 22'(signed'(q[16*i+:16])); end
endmodule
