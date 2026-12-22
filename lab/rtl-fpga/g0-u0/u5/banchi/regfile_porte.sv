// Involucro nostro per il convertitore: il chip del banco regfile (iamavolk/UVM_3.1_Testbench, f6afd725, tb/regfile.sv)
// ha come porta un'interface, che il convertitore non prende in cima; qui l'interface sta dentro e le porte sono fili.
module regfile_porte (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       wr_en,
    input  logic       rd_en,
    input  logic [3:0] addr,
    input  logic [7:0] wdata,
    output logic [7:0] rdata
);
    regfile_if vif (.clk(clk));
    assign vif.rst_n = rst_n;
    assign vif.wr_en = wr_en;
    assign vif.rd_en = rd_en;
    assign vif.addr  = addr;
    assign vif.wdata = wdata;
    assign rdata = vif.rdata;
    regfile dut (.vif(vif));
endmodule
