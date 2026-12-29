module g1(input logic clk, en, input logic [7:0] a, input logic we, input logic [15:0] d, output logic [15:0] q); // sram behind a clock gate
 logic l; always_latch if(!clk) l=en; wire gck=clk&l; logic [15:0] m[256]; always_ff @(posedge gck) if(we) m[a]<=d; else q<=m[a]; endmodule
module g2(input logic clk, rst_n, input logic [6:0] a, input logic we, input logic [15:0] d, output logic [15:0] q); // sram on clk/2
 logic t; always_ff @(posedge clk or negedge rst_n) if(!rst_n) t<=0; else t<=~t; logic [15:0] m[128]; always_ff @(posedge t) begin if(we) m[a]<=d; q<=m[a]; end endmodule
module g3(input logic clk, rst_n, input logic [6:0] a, input logic we, input logic [1:0] be, input logic [15:0] d, output logic [15:0] q); // the same, bytes, cleared by a loop
 logic t; always_ff @(posedge clk or negedge rst_n) if(!rst_n) t<=0; else t<=~t; logic [15:0] m[128]; always_ff @(posedge t) begin for(int i=0;i<2;i++) if(we&be[i]) m[a][8*i+:8]<=d[8*i+:8]; q<=m[a]; end endmodule
module g4(input logic clk, rst_n, input logic [7:0] d, output logic [7:0] q[0:69]); // delay line of 70 on a divided clock
 logic t; always_ff @(posedge clk or negedge rst_n) if(!rst_n) t<=0; else t<=~t; logic [7:0] s[0:69]; always_ff @(posedge t) begin s[0]<=d; for(int i=1;i<70;i++) s[i]<=s[i-1]; end assign q=s; endmodule
module g5(input logic clk, input logic [6:0] a, input logic we, input logic [15:0] d, output logic [15:0] q); // array latch memory (standard cell memory)
 logic [15:0] m[128]; logic [6:0] ar; logic w; always_ff @(posedge clk) begin ar<=a; w<=we; end always_latch if(!clk&w) m[ar]=d; assign q=m[a]; endmodule
module g6(input logic clk, input logic [6:0] a, input logic we, input logic [15:0] d, output logic [15:0] q); // a table of wires, comb loop free, big copy
 logic [15:0] m[128], n[128]; always_ff @(posedge clk) m<=n; always_comb begin n=m; if(we) n[a]=d; end assign q=m[a]; endmodule
