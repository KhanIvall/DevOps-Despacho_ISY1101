const despachosUrl =
  import.meta.env.VITE_API_DESPACHOS_URL ?? "http://localhost:8081";
const ventasUrl = import.meta.env.VITE_API_VENTAS_URL ?? "http://localhost:8080";

export const API = {
  despachos: `${despachosUrl}/api/v1/despachos`,
  ventas: `${ventasUrl}/api/v1/ventas`,
};
