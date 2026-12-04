-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.usuario (
  id_usuario integer NOT NULL DEFAULT nextval('usuario_id_usuario_seq'::regclass),
  nome character varying NOT NULL,
  email character varying NOT NULL UNIQUE,
  senha_hash character varying NOT NULL,
  cpf_criptografado character varying UNIQUE,
  tipo_perfil USER-DEFINED NOT NULL,
  data_nascimento date NOT NULL,
  idioma_preferido character varying,
  eh_assinante_premium boolean DEFAULT false,
  termo_lgpd_aceito boolean NOT NULL,
  data_criacao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario)
);
CREATE TABLE public.ingrediente (
  id_ingrediente integer NOT NULL DEFAULT nextval('ingrediente_id_ingrediente_seq'::regclass),
  nome character varying NOT NULL UNIQUE,
  categoria character varying NOT NULL,
  unidade_medida_padrao character varying NOT NULL,
  CONSTRAINT ingrediente_pkey PRIMARY KEY (id_ingrediente)
);
CREATE TABLE public.receita (
  id_receita integer NOT NULL DEFAULT nextval('receita_id_receita_seq'::regclass),
  fk_usuario integer,
  titulo character varying NOT NULL,
  modo_preparo text NOT NULL,
  tempo_preparo_minutos integer NOT NULL,
  nivel_dificuldade USER-DEFINED,
  eh_exclusiva_premium boolean DEFAULT false,
  data_cadastro timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT receita_pkey PRIMARY KEY (id_receita),
  CONSTRAINT fk_receita_usuario FOREIGN KEY (fk_usuario) REFERENCES public.usuario(id_usuario)
);
CREATE TABLE public.ingrediente_receita (
  id_ingrediente_receita integer NOT NULL DEFAULT nextval('ingrediente_receita_id_ingrediente_receita_seq'::regclass),
  fk_receita integer NOT NULL,
  fk_ingrediente integer NOT NULL,
  quantidade numeric NOT NULL,
  unidade_medida character varying NOT NULL,
  fk_ingrediente_substituto integer,
  eh_obrigatorio boolean DEFAULT true,
  CONSTRAINT ingrediente_receita_pkey PRIMARY KEY (id_ingrediente_receita),
  CONSTRAINT fk_ingrediente_receita_receita FOREIGN KEY (fk_receita) REFERENCES public.receita(id_receita),
  CONSTRAINT fk_ingrediente_receita_ingrediente FOREIGN KEY (fk_ingrediente) REFERENCES public.ingrediente(id_ingrediente),
  CONSTRAINT fk_ingrediente_receita_substituto FOREIGN KEY (fk_ingrediente_substituto) REFERENCES public.ingrediente(id_ingrediente)
);
CREATE TABLE public.despensa_virtual (
  id_despensa_virtual integer NOT NULL DEFAULT nextval('despensa_virtual_id_despensa_virtual_seq'::regclass),
  fk_usuario integer NOT NULL,
  fk_ingrediente integer NOT NULL,
  quantidade numeric NOT NULL,
  unidade_medida character varying NOT NULL,
  data_atualizacao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT despensa_virtual_pkey PRIMARY KEY (id_despensa_virtual),
  CONSTRAINT fk_despensa_virtual_usuario FOREIGN KEY (fk_usuario) REFERENCES public.usuario(id_usuario),
  CONSTRAINT fk_despensa_virtual_ingrediente FOREIGN KEY (fk_ingrediente) REFERENCES public.ingrediente(id_ingrediente)
);
CREATE TABLE public.mercado_parceiro (
  id_mercado_parceiro integer NOT NULL DEFAULT nextval('mercado_parceiro_id_mercado_parceiro_seq'::regclass),
  fk_usuario integer NOT NULL,
  nome_fantasia character varying NOT NULL,
  cnpj character varying NOT NULL UNIQUE,
  valor_pedido_minimo numeric NOT NULL,
  latitude numeric NOT NULL,
  longitude numeric NOT NULL,
  ativo boolean DEFAULT true,
  CONSTRAINT mercado_parceiro_pkey PRIMARY KEY (id_mercado_parceiro),
  CONSTRAINT fk_mercado_parceiro_usuario FOREIGN KEY (fk_usuario) REFERENCES public.usuario(id_usuario)
);
CREATE TABLE public.estoque_mercado (
  id_estoque_mercado integer NOT NULL DEFAULT nextval('estoque_mercado_id_estoque_mercado_seq'::regclass),
  fk_mercado_parceiro integer NOT NULL,
  fk_ingrediente integer NOT NULL,
  preco_unitario numeric NOT NULL,
  quantidade_disponivel numeric NOT NULL,
  CONSTRAINT estoque_mercado_pkey PRIMARY KEY (id_estoque_mercado),
  CONSTRAINT fk_estoque_mercado_mercado FOREIGN KEY (fk_mercado_parceiro) REFERENCES public.mercado_parceiro(id_mercado_parceiro),
  CONSTRAINT fk_estoque_mercado_ingrediente FOREIGN KEY (fk_ingrediente) REFERENCES public.ingrediente(id_ingrediente)
);
CREATE TABLE public.cupom_desconto (
  id_cupom_desconto integer NOT NULL DEFAULT nextval('cupom_desconto_id_cupom_desconto_seq'::regclass),
  fk_mercado_parceiro integer,
  codigo_cupom character varying NOT NULL UNIQUE,
  percentual_desconto numeric,
  valor_desconto_fixo numeric,
  data_validade timestamp without time zone NOT NULL,
  ativo boolean DEFAULT true,
  CONSTRAINT cupom_desconto_pkey PRIMARY KEY (id_cupom_desconto),
  CONSTRAINT fk_cupom_desconto_mercado FOREIGN KEY (fk_mercado_parceiro) REFERENCES public.mercado_parceiro(id_mercado_parceiro)
);
CREATE TABLE public.pedido (
  id_pedido integer NOT NULL DEFAULT nextval('pedido_id_pedido_seq'::regclass),
  fk_usuario_cliente integer NOT NULL,
  fk_mercado_parceiro integer NOT NULL,
  fk_usuario_entregador integer,
  fk_cupom_desconto integer,
  tipo_entrega USER-DEFINED NOT NULL,
  status_pedido USER-DEFINED NOT NULL,
  permite_substituicao_marca boolean NOT NULL DEFAULT false,
  valor_subtotal numeric NOT NULL,
  valor_desconto numeric DEFAULT 0.00,
  valor_total numeric NOT NULL,
  data_pedido timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pedido_pkey PRIMARY KEY (id_pedido),
  CONSTRAINT fk_pedido_cliente FOREIGN KEY (fk_usuario_cliente) REFERENCES public.usuario(id_usuario),
  CONSTRAINT fk_pedido_mercado FOREIGN KEY (fk_mercado_parceiro) REFERENCES public.mercado_parceiro(id_mercado_parceiro),
  CONSTRAINT fk_pedido_entregador FOREIGN KEY (fk_usuario_entregador) REFERENCES public.usuario(id_usuario),
  CONSTRAINT fk_pedido_cupom FOREIGN KEY (fk_cupom_desconto) REFERENCES public.cupom_desconto(id_cupom_desconto)
);
CREATE TABLE public.item_pedido (
  id_item_pedido integer NOT NULL DEFAULT nextval('item_pedido_id_item_pedido_seq'::regclass),
  fk_pedido integer NOT NULL,
  fk_ingrediente integer NOT NULL,
  quantidade numeric NOT NULL,
  preco_unitario numeric NOT NULL,
  foi_substituido boolean DEFAULT false,
  CONSTRAINT item_pedido_pkey PRIMARY KEY (id_item_pedido),
  CONSTRAINT fk_item_pedido_pedido FOREIGN KEY (fk_pedido) REFERENCES public.pedido(id_pedido),
  CONSTRAINT fk_item_pedido_ingrediente FOREIGN KEY (fk_ingrediente) REFERENCES public.ingrediente(id_ingrediente)
);




select
       pedido.id_pedido,
       usuario.nome as nome_cliente,
       ingrediente.nome as nome_ingrediente,
       item_pedido.quantidade,
       item_pedido.preco_unitario
FROM
       item_pedido
INNER join
       pedido
ON item_pedido.fk_pedido = pedido.id_pedido
INNER join
       usuario
ON pedido.fk_usuario_cliente = usuario.id_usuario
INNER join
       ingrediente
ON item_pedido.fk_ingrediente = ingrediente.id_ingrediente
WHERE
       item_pedido.foi_substituido = true
ORDER BY
       pedido.id_pedido ASC;

