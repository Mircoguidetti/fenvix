module t(input logic clk, rst, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 typedef struct packed { logic v; logic [6:0] d; } p_t;
 p_t [4:0] w;
 assign w[4] = a;
 for (genvar i=0;i<4;i++) begin
  assign w[i].v = w[i+1].v & en;
  always_ff @(posedge clk) if (rst) w[i].d <= 0; else if (w[i].v) w[i].d <= w[i+1].d;
 end
 assign y = w[s];
endmodule
