import { Platform } from 'react-native';
import AsyncStorage from '@react-native-async-storage/async-storage';

const RENDER_API_URL = 'https://ishingiro-backend.onrender.com/api';
const ENV_API_URL = process.env.EXPO_PUBLIC_API_URL;
const API_BASE_URL =
  ENV_API_URL && !/(localhost|127\.0\.0\.1|10\.0\.2\.2)/i.test(ENV_API_URL)
    ? ENV_API_URL
    : Platform.select({
        web: RENDER_API_URL,
        default: RENDER_API_URL,
      });

function normalizeOptions(optionsOrMethod, body, headers) {
  if (typeof optionsOrMethod === 'string') {
    return {
      method: optionsOrMethod,
      body,
      headers: headers || {},
    };
  }
  return optionsOrMethod || {};
}

export const apiRequest = async (endpoint, optionsOrMethod = {}, body, headers) => {
  const options = normalizeOptions(optionsOrMethod, body, headers);
  const token = await AsyncStorage.getItem('token');
  const isFormData = typeof FormData !== 'undefined' && options.body instanceof FormData;

  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    ...options,
    headers: {
      ...(isFormData ? {} : { 'Content-Type': 'application/json' }),
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...(options.headers || {}),
    },
    body:
      options.body && !isFormData && typeof options.body !== 'string'
        ? JSON.stringify(options.body)
        : options.body,
  });

  let data = null;
  const contentType = response.headers.get('content-type') || '';
  if (contentType.includes('application/json')) {
    data = await response.json();
  } else {
    const text = await response.text();
    data = text ? { message: text } : null;
  }

  if (!response.ok) {
    const message = data?.error || data?.message || 'API request failed';
    throw new Error(message);
  }

  return data;
};
