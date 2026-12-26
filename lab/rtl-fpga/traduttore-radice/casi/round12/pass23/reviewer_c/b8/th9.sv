
module th9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); typedef enum logic [1:0] {A,B} t0; always_comb begin logic [1:0] z; z=B; y=z; end if(1) begin:h typedef enum logic [1:0] {B=3} t1; end assign e=1; endmodule 
