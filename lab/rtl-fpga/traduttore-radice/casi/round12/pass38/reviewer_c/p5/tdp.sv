module tdp #(parameter W=36, D=512, A=9)(input logic clk, clk2, input logic ea, eb, input logic [3:0] wea, web, input logic [A-1:0] aa, ab, input logic [W-1:0] da, db, output logic [W-1:0] qa, qb);
  (* ram_style="block" *) logic [W-1:0] ram [D-1:0]; logic [W-1:0] pa; 
  always @(posedge clk) if (ea) begin for (int i=0;i<4;i++) if (wea[i]) ram[aa][i*9+:9] <= da[i*9+:9]; pa <= ram[aa]; end always_ff @(posedge clk) qa <= pa;
  always @(posedge clk2) if (eb) begin for (int i=0;i<4;i++) if (web[i]) ram[ab][i*9+:9] <= db[i*9+:9]; qb <= ram[ab]; end
endmodule
