//C clk=4@0 rst_n

module case_1612000021(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [71:0] o, output [0:0] p);
logic [7:0] la0 [0:3]; logic [1:0] lw0; logic [7:0] ld0; logic le0; always_ff @(posedge clk) begin lw0 <= 2'({a[2:0], b[7:4]}); ld0 <= b; le0 <= f; end for (genvar g = 0; g < 4; g++) begin : lg0 wire ws = le0 & (lw0 == g) & ~clk; always_latch if (ws) la0[g] <= ld0; end
wire [7:0] w0_ = (la0[2'(b)] ^ la0[2]);
logic [7:0] l1a, l1b; always_latch if (clk) l1a = a; always_latch if (!clk) l1b = l1a + 1;
logic [7:0] l2a, l2b; always_latch if (clk) l2a = a; always_latch if (!clk) l2b = l2a + 1;
wire [7:0] w1_ = l2b;
function automatic logic k3_f(input logic x, input logic y); return ~(x & y); endfunction logic k3_l; always_latch if (!clk) k3_l = (f ^ b[2]); wire k3 = k3_f(clk, k3_l);
wire [7:0] w2_ = w1_;
logic s03, s13, r03, r13; wire sl3 = l2a[5]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r03 <= 0; else r03 <= !sl3 & !s13; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s03 <= 0; else s03 <= r03; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r13 <= 0; else r13 <= sl3 & !s03; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s13 <= 0; else s13 <= r13; wire cx3 = (clk & s03) | (clk & s13); logic [7:0] cq3; always_ff @(posedge cx3 or negedge rst_n) if (!rst_n) cq3 <= 0; else cq3 <= cq3 + 1;
wire [7:0] w3_ = cq3;
logic [7:0] q4 = 8'd252; always_ff @(posedge cx3 or negedge rst_n) if (!rst_n) q4 <= 8'd22; else if ((en ^ l1b[0])) q4 <= b;
assign o = {w0_, l1a, l1b, l2a, l2b, w1_, w2_, w3_, q4}; assign p = {1'b0};
endmodule
